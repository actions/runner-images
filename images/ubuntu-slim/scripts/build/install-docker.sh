#!/bin/bash -e
################################################################################
##  File:  install-docker.sh
##  Desc:  Install Docker CLI, plugins (Compose, Buildx) and the Docker Engine.
##         The runner container does not run in Privileged mode, so it cannot start the daemon itself.
##         The engine is included so the same image can run as a privileged dockerd sidecar,
##         which the runner container reaches through DOCKER_HOST.
################################################################################

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo \
  "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update

# Install Docker components
# docker-ce-cli: Docker command line interface
# docker-buildx-plugin: Build with BuildKit
# docker-compose-plugin: Docker Compose
# docker-ce, containerd.io: Docker Engine, used only when the image runs as the dockerd sidecar
apt-get install --no-install-recommends -y \
    docker-ce-cli \
    docker-buildx-plugin \
    docker-compose-plugin \
    docker-ce \
    containerd.io
