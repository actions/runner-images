#!/bin/bash -e -o pipefail

download_with_retry() {
    url=$1
    download_path=$2

    if [ -z "$download_path" ]; then
        download_path="/tmp/$(basename "$url")"
    fi

    echo "Downloading package from $url to $download_path..." >&2

    interval=30
    download_start_time=$(date +%s)

    for ((retries=20; retries>0; retries--)); do
        attempt_start_time=$(date +%s)
        if http_code=$(curl -4sSLo "$download_path" "$url" -w '%{http_code}'); then
            attempt_seconds=$(($(date +%s) - attempt_start_time))
            if [ "$http_code" -eq 200 ]; then
                echo "Package downloaded in $attempt_seconds seconds" >&2
                break
            else
                echo "Received HTTP status code $http_code after $attempt_seconds seconds" >&2
            fi
        else
            attempt_seconds=$(($(date +%s) - attempt_start_time))
            echo "Package download failed in $attempt_seconds seconds" >&2
        fi

        if [ $retries -eq 0 ]; then
            total_seconds=$(($(date +%s) - download_start_time))
            echo "Package download failed after $total_seconds seconds" >&2
            exit 1
        fi

        echo "Waiting $interval seconds before retrying (retries left: $retries)..." >&2
        sleep $interval
    done

    echo "$download_path"
}

is_Arm64() {
    [ "$(arch)" = "arm64" ]
}

is_GoldenGate() {
    [ "$OSTYPE" = "darwin26" ]
}

is_GoldenGateArm64() {
    is_GoldenGate && is_Arm64
}

is_Tahoe() {
    [ "$OSTYPE" = "darwin25" ]
}

is_TahoeArm64() {
    is_Tahoe && is_Arm64
}

is_TahoeX64() {
    is_Tahoe && ! is_Arm64
}

is_Sequoia() {
    [ "$OSTYPE" = "darwin24" ]
}

is_SequoiaArm64() {
    is_Sequoia && is_Arm64
}

is_SequoiaX64() {
    is_Sequoia && ! is_Arm64
}

is_Sonoma() {
    [ "$OSTYPE" = "darwin23" ]
}

is_SonomaArm64() {
    is_Sonoma && is_Arm64
}

is_SonomaX64() {
    is_Sonoma && ! is_Arm64
}

get_toolset_value() {
    local toolset_path=$(echo "$IMAGE_FOLDER/toolset.json")
    local query=$1
    echo "$(jq -r "$query" $toolset_path)"
}

# brew provides package bottles for different macOS versions
# The 'brew install' command will fail if a package bottle does not exist
# Use the '--build-from-source' option to build from source in this case
brew_smart_install() {
    local tool_name=$1
    local no_deps_update=$2

    # Intel installs formulae from the homebrew-core snapshot set up in install-homebrew.sh
    if ! is_Arm64; then
        local -x HOMEBREW_NO_INSTALL_FROM_API=1
    fi

    echo "Downloading $tool_name..."

    # get deps & cache em

    failed=true
    for i in {1..10}; do
        brew deps $tool_name > /tmp/$tool_name && failed=false || sleep 60
        [ "$failed" = false ] && break
    done

    if [ "$failed" = true ]; then
       echo "Failed: brew deps $tool_name"
       exit 1;
    fi

    for dep in $(cat /tmp/$tool_name) $tool_name; do

    failed=true
    for i in {1..10}; do
        brew --cache $dep >/dev/null && failed=false || sleep 60
        [ "$failed" = false ] && break
    done

    if [ "$failed" = true ]; then
       echo "Failed: brew --cache $dep"
       exit 1;
    fi
    done

    # Install failures are mostly build errors that won't pass on retry, so only allow a few attempts for network errors
    failed=true
    for i in {1..3}; do
        HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=$no_deps_update brew install "$tool_name" && failed=false || sleep 60
        [ "$failed" = false ] && break
    done

    if [ "$failed" = true ]; then
       echo "Failed: brew install $tool_name"
       exit 1;
    fi
}

brew_install_pinned_formula() {
    local formula_name=$1
    local formula_file=$2
    local commit_hash=$3
    local no_deps_update=$4

    # If no_deps_update is not specified, default to 0 (update already installed dependencies as usual)
    if [ -z "$no_deps_update" ]; then
        no_deps_update=0
    elif [ "$no_deps_update" -ne 1 ] && [ "$no_deps_update" -ne 0 ]; then
        echo "Invalid value for no_deps_update: $no_deps_update. Must be 0 or 1."
        exit 1
    fi

    echo "Installing pinned formula: $formula_name"

    local FORMULA_URL="https://raw.githubusercontent.com/Homebrew/homebrew-core/$commit_hash/Formula/$formula_file"
    local FORMULA_PATH
    FORMULA_PATH="$(brew --repository)/Library/Taps/homebrew/homebrew-core/Formula/$formula_file"

    if [[ -f "$FORMULA_PATH" ]]; then
        echo "Removing existing formula at $FORMULA_PATH"
        rm "$FORMULA_PATH"
    fi

    mkdir -p "$(dirname "$FORMULA_PATH")"
    curl -fsSL "$FORMULA_URL" -o "$FORMULA_PATH"
    echo "Downloaded formula to $FORMULA_PATH"

    HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_FROM_API=1 HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=$no_deps_update brew install "$formula_name"
}

configure_system_tccdb () {
    local values=$1
    local dbPath="/Library/Application Support/com.apple.TCC/TCC.db"
    local sqlQuery="INSERT OR IGNORE INTO access VALUES($values);"
    sudo sqlite3 "$dbPath" "$sqlQuery"
}

configure_user_tccdb () {
    local values=$1
    local dbPath="$HOME/Library/Application Support/com.apple.TCC/TCC.db"
    local sqlQuery="INSERT OR IGNORE INTO access VALUES($values);"
    sqlite3 "$dbPath" "$sqlQuery"
}

resolve_github_release_asset_url() {
    local repo=$1
    local filter=$2
    local version=${3:-"*"}
    local api_pat=$4

    page_size="100"

    [ -n "$api_pat" ] && authString=(-H "Authorization: token ${api_pat}")

    json=$(curl "${authString[@]}" -fsSL "https://api.github.com/repos/${repo}/releases?per_page=${page_size}")

    if [[ $version == "latest" ]]; then
        tag_name=$(echo $json | jq -r '.[].tag_name' | sort --unique --version-sort | egrep -v ".*-[a-z]|beta" | tail -n 1)
    elif [[ $version == *"*"* ]]; then
        tag_name=$(echo $json | jq -r '.[].tag_name' | sort --unique --version-sort | egrep -v ".*-[a-z]|beta" | egrep "${version}" | tail -n 1)
    else
        tag_name=$(echo $json | jq -r '.[].tag_name' | sort --unique --version-sort | egrep -v ".*-[a-z]|beta" | egrep "${version}")
    fi

    download_url=$(echo $json | jq -r ".[] | select(.tag_name==\"${tag_name}\").assets[].browser_download_url | select(${filter})" | head -n 1)
    if [ -z "$download_url" ]; then
        echo "Failed to parse a download url for the '${tag_name}' tag using '${filter}' filter"
        exit 1
    fi

    echo $download_url
}

# Close all finder windows because they can interfere with UI tests
close_finder_window() {
    osascript -e 'tell application "Finder" to close windows'
}

get_arch() {
    arch=$(arch)
    if [[ $arch == "arm64" ]]; then
        echo "arm64"
    else
        echo "x64"
    fi
}

use_checksum_comparison() {
    local file_path=$1
    local checksum=$2
    local sha_type=${3:-"256"}

    echo "Performing checksum verification"

    if [[ ! -f "$file_path" ]]; then
        echo "File not found: $file_path"
        exit 1
    fi

    local_file_hash=$(shasum --algorithm "$sha_type" "$file_path" | awk '{print $1}')

    if [[ "$local_file_hash" != "$checksum" ]]; then
        echo "Checksum verification failed. Expected hash: $checksum; Actual hash: $local_file_hash."
        exit 1
    else
        echo "Checksum verification passed"
    fi
}

brew_install_pinned_cask() {
    local cask_name=$1
    local cask_url=$2
    local temp_tap="local/temp"

    echo "Installing pinned cask: $cask_name"

    if brew tap | grep -Fxq "$temp_tap"; then
        echo "Temp Tap already exists"
    else
        echo "No temp Tap found. Creating a new one"
        brew tap-new "$temp_tap"
        brew trust --tap "$temp_tap"
    fi

    TAP_DIR="$(brew --repository "$temp_tap")"
    CASKS_DIR="$TAP_DIR/Casks"
    if [[ -d "$CASKS_DIR" ]]; then
        echo "Casks directory already exists"
    else
        echo "Casks directory does not exist. Creating a new one"
        mkdir -p "$CASKS_DIR"
    fi
    
    curl -fsSL "$cask_url" -o "$CASKS_DIR/${cask_name}.rb"
    
    brew install --cask "$temp_tap/$cask_name"
}

# WARNING! This function WILL fail if some packages/casks are installed from a temporary tap and the tap is not cleaned up after installation.
# This is intended behavior - no temporary taps should be left behind after installation. 
brew_cleanup_temp_tap() {
    local temp_tap="local/temp"

    if brew tap | grep -Fxq "$temp_tap"; then
        echo "Temp Tap exists, cleaning up..."
        brew untrust --tap "$temp_tap" -v
        brew untap "$temp_tap" -v
    else
        echo "No Temp Tap found. Nothing to clean up."
    fi
}
