#!/bin/bash -e
################################################################################
##  File:  install-docker.sh
##  Desc:  Install docker onto the image
##  Supply chain security: amazon-ecr-credential-helper - dynamic checksum validation
################################################################################

# Source the helpers for use with the script
source $HELPER_SCRIPTS/install.sh
source $HELPER_SCRIPTS/os.sh

if is_x64; then
  docker_arch="amd64"
elif is_arm64; then
  docker_arch="arm64"
else
  echo "Unsupported architecture"
  exit 1
fi

REPO_URL="https://download.docker.com/linux/ubuntu"
GPG_KEY="/usr/share/keyrings/docker.gpg"
REPO_PATH="/etc/apt/sources.list.d/docker.list"
os_codename=$(lsb_release -cs)

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o $GPG_KEY
echo "deb [arch=$docker_arch signed-by=$GPG_KEY] $REPO_URL ${os_codename} stable" > $REPO_PATH
apt-get update

# Docker 29 uses the containerd image store by default, which keeps both compressed and unpacked layers.
# Use the classic image store on Ubuntu 26.04, as on Ubuntu 24.04 (Docker 28), to reduce disk usage: https://github.com/actions/runner-images/issues/15233
# The configuration must exist before the daemon first starts, so that the preloaded images below use the same image store.
if is_ubuntu26; then
    mkdir -p /etc/docker
    echo '{"features": {"containerd-snapshotter": false}}' > /etc/docker/daemon.json
fi

# Install docker components which available via apt-get
# Using toolsets keep installation order to install dependencies before the package in order to control versions

components=$(get_toolset_value '.docker.components[] .package')
for package in $components; do
    version=$(get_toolset_value ".docker.components[] | select(.package == \"$package\") | .version")
    if [[ $version == "latest" ]]; then
        apt-get install --no-install-recommends "$package"
    else
        version_string=$(apt-cache madison "$package" | awk '{ print $3 }' | grep "$version" | grep "$os_codename" | head -1)
        apt-get install --no-install-recommends "${package}=${version_string}"
    fi
done

# Install plugins that are best installed from the GitHub repository
# Be aware that `url` built from github repo name and plugin name because of current repo naming for those plugins

case "$docker_arch" in
    amd64) arch_pattern="amd64|x86_64" ;;
    arm64) arch_pattern="arm64|aarch64" ;;
esac

plugins=$(get_toolset_value '.docker.plugins[] .plugin')
for plugin in $plugins; do
    version=$(get_toolset_value ".docker.plugins[] | select(.plugin == \"$plugin\") | .version")
    filter=$(get_toolset_value ".docker.plugins[] | select(.plugin == \"$plugin\") | .asset")

    # Toolset asset filters are architecture-specific strings (e.g. "linux-arm64"), unlike the
    # engine arch above, which is machine-detected. Fail fast instead of silently installing a
    # plugin binary that doesn't match the host, which fails at runtime with "exec format error".
    if ! [[ "$filter" =~ ($arch_pattern) ]]; then
        echo "Error: host architecture is '$docker_arch' but toolset plugin '$plugin' targets asset '$filter'." >&2
        echo "This build definition/toolset combination doesn't match the host it's running on." >&2
        exit 1
    fi

    url=$(resolve_github_release_asset_url "docker/$plugin" "endswith(\"$filter\")" "$version")
    binary_path=$(download_with_retry "$url" "/tmp/docker-$plugin")
    mkdir -pv "/usr/libexec/docker/cli-plugins"
    install "$binary_path" "/usr/libexec/docker/cli-plugins/docker-$plugin"
done

# docker from official repo introduced different GID generation: https://github.com/actions/runner-images/issues/8157
gid=$(cut -d ":" -f 3 /etc/group | grep "^1..$" | sort -n | tail -n 1 | awk '{ print $1+1 }')
groupmod -g "$gid" docker

# Create systemd-tmpfiles configuration for Docker
cat <<EOF | sudo tee /etc/tmpfiles.d/docker.conf
L /run/docker.sock - - - - root docker 0770
EOF

# Reload systemd-tmpfiles to apply the new configuration
systemd-tmpfiles --create /etc/tmpfiles.d/docker.conf

# Enable docker.service
systemctl is-active --quiet docker.service || systemctl start docker.service
systemctl is-enabled --quiet docker.service || systemctl enable docker.service

# Docker daemon takes time to come up after installing
sleep 10
docker info

if [[ "${IMAGE_BUILD_TARGET:-}" == docker ]]; then
    echo "Skipping VM image preloads for the Docker build target."
elif ! is_ubuntu22; then
    # Pull Dependabot docker image
    # The image is published for amd64 only, so pin the platform to keep ARM64 pulls working: https://github.com/dependabot/dependabot-core/issues/15874
    docker pull --platform linux/amd64 ghcr.io/dependabot/dependabot-updater-core:latest

    # Pull AW docker images
    docker pull ghcr.io/github/gh-aw-mcpg:latest
    docker pull ghcr.io/github/gh-aw-firewall/agent:latest
    docker pull ghcr.io/github/gh-aw-firewall/api-proxy:latest
    docker pull ghcr.io/github/gh-aw-firewall/squid:latest
    docker pull ghcr.io/github/github-mcp-server:latest
fi

# Download amazon-ecr-credential-helper
aws_latest_release_url="https://api.github.com/repos/awslabs/amazon-ecr-credential-helper/releases/latest"
aws_helper_url=$(curl -fsSL "${aws_latest_release_url}" | jq -r '.body' | awk -F'[()]' '/linux-'"${docker_arch}"'/ {print $2}')
aws_helper_binary_path=$(download_with_retry "$aws_helper_url")

# Supply chain security - amazon-ecr-credential-helper
aws_helper_external_hash=$(get_checksum_from_url "${aws_helper_url}.sha256" "docker-credential-ecr-login" "SHA256")
use_checksum_comparison "$aws_helper_binary_path" "$aws_helper_external_hash"

# Install amazon-ecr-credential-helper
install "$aws_helper_binary_path" "/usr/bin/docker-credential-ecr-login"

# Cleanup custom repositories
rm $GPG_KEY
rm $REPO_PATH

invoke_tests "Tools" "Docker"
