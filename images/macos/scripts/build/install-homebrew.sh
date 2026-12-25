#!/bin/bash -e -o pipefail
################################################################################
##  File:  install-homebrew.sh
##  Desc:  Install Homebrew
################################################################################

source ~/utils/utils.sh

arch=$(get_arch)

echo "Installing Homebrew..."
if is_Arm64; then
    # For ARM64 architecture, download the latest Homebrew installer script
    homebrew_installer_path=$(download_with_retry "https://raw.githubusercontent.com/Homebrew/install/master/install.sh")
else
    # For Intel architecture, download the pinned Homebrew installer script
    # Homebrew dropped support for MacOS Intel since v 7.0.0
    # https://github.com/Homebrew/install/pull/1140
    homebrew_installer_path=$(download_with_retry "https://raw.githubusercontent.com/Homebrew/install/0f5b7666a65fc2d1a2615549f02771353c250f9a/install.sh")
fi
/bin/bash $homebrew_installer_path

if [[ $arch == "arm64" ]]; then
    /opt/homebrew/bin/brew update
    /opt/homebrew/bin/brew upgrade
    /opt/homebrew/bin/brew upgrade --cask
    /opt/homebrew/bin/brew cleanup
    eval "$(/opt/homebrew/bin/brew shellenv)"
else
    # Homebrew stopped building Intel bottles on 2026-09-02,
    # so Intel installs formulae from the last homebrew-core commit before that
    SNAPSHOT_COMMIT=9e0071fca71f307d466b49e932a3a418931b1543
    homebrew_core_path="$(brew --repository)/Library/Taps/homebrew/homebrew-core"
    echo "Path to homebrew-core: $homebrew_core_path"
    git init --quiet "$homebrew_core_path"
    git -C "$homebrew_core_path" remote add origin https://github.com/Homebrew/homebrew-core
    git -C "$homebrew_core_path" fetch --depth 1 origin "$SNAPSHOT_COMMIT"
    git -C "$homebrew_core_path" checkout --quiet FETCH_HEAD
fi

echo "Disabling Homebrew analytics..."
brew analytics off

# jq is required for further installation scripts
echo "Installing jq..."
brew_smart_install jq

echo "Installing curl..."
if is_Arm64; then
    brew_smart_install ca-certificates
else
    # Intel uses a pinned homebrew-core snapshot whose ca-certificates formula
    # predates the excluded-root remediation; pin the remediated formula instead.
    # https://github.com/actions/runner-images/issues/15191
    CA_CERTS_COMMIT=d5ec40c59f620944528ddde0306c425f39169589
    brew_install_pinned_formula "ca-certificates" "c/ca-certificates.rb" "$CA_CERTS_COMMIT"

    # For the Intel images curl dependency openssl@3 stopped to work, using pinned commit
    COMMIT=ac0bc95fef0e5aed25b3662f6271020410cfbc3d
    FILE_NAME="o/openssl@3.rb"
    FORMULA_NAME="openssl@3"
    brew_install_pinned_formula "$FORMULA_NAME" "$FILE_NAME" "$COMMIT"
fi
# Regenerate the Homebrew CA bundle from the current macOS System Keychain roots
# https://github.com/actions/runner-images/issues/15191
brew postinstall ca-certificates
brew_smart_install curl

echo "Installing wget..."
brew_smart_install "wget"
