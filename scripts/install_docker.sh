#!/bin/bash
## Installs Docker from the Debian repository (not from Docker's own repository).
## Must be run as root (fresh_vps_init.sh does that)
set -euo pipefail

## Debian 12 and older don't have the docker-cli package and only have the old
## Compose v1 (no `docker compose` command), so Debian 13 (trixie) or newer is needed
. /etc/os-release
if [[ "${ID:-}" != "debian" || "${VERSION_ID:-0}" -lt 13 ]]; then
  echo "Debian 13 (trixie) or newer is needed, this is: ${PRETTY_NAME:-unknown}" >&2
  exit 1
fi

apt update -y
apt install ca-certificates curl -y

# docker from debian repository - so that it will be updated if security upgrades are needed
## - docker.io, docker-cli: the docker daemon and the docker command
## - docker-compose, docker-buildx: `docker compose` and building images with BuildKit
## - rootlesskit, slirp4netns, uidmap, dbus-user-session: needed to run docker as a normal
##   user instead of root (set up by setup_docker_rootless.sh)
apt install docker.io docker-cli docker-compose docker-buildx rootlesskit slirp4netns uidmap dbus-user-session -y

##apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin uidmap dbus-user-session docker-ce-rootless-extras -y (this is removed as previous installs docker from debian repository)

## Installing docker.io starts the system-wide docker daemon, which runs as root.
## Docker runs only as the auto-deploy user (rootless), so switch the root one off.
systemctl disable --now docker.service docker.socket
