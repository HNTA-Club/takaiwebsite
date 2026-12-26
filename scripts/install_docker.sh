#!/bin/bash
## Installs Docker from the Debian repository (not from Docker's own repository).
## Must be run as root (fresh_vps_init.sh does that)
set -euo pipefail

## Needs Debian 13 (trixie) or newer: older Debian has no docker-cli package
## and only the old Compose, without the `docker compose` command
source /etc/os-release ## sets ID (e.g. "debian"), VERSION_ID (e.g. "13") and PRETTY_NAME
if [ "$ID" != "debian" ] || [ "$VERSION_ID" -lt 13 ]; then
  echo "This needs Debian 13 or newer, but this is $PRETTY_NAME" >&2
  exit 1
fi

apt update -y
apt install ca-certificates curl -y

# docker from debian repository - so that it will be updated if security upgrades are needed
## What each package is for:
##   docker.io      - the Docker daemon
##   docker-cli     - the docker command
##   docker-compose - the `docker compose` command
##   docker-buildx  - builds the images
##   rootlesskit, slirp4netns, uidmap, dbus-user-session
##                  - needed to run Docker as a normal user instead of root
##                    (setup_docker_rootless.sh sets that up)
apt install docker.io docker-cli docker-compose docker-buildx rootlesskit slirp4netns uidmap dbus-user-session -y

##apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin uidmap dbus-user-session docker-ce-rootless-extras -y (this is removed as previous installs docker from debian repository)

## Installing docker.io starts the system-wide docker daemon, which runs as root.
## Docker runs only as the auto-deploy user (rootless), so switch the root one off.
systemctl disable --now docker.service docker.socket
