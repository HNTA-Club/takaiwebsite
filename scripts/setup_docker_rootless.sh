#!/bin/bash
#
# Makes Docker run as the auto-deploy user instead of root ("rootless Docker").
#
# auto-deploy gets its own Docker daemon, which runs as auto-deploy. Containers
# it starts can't do more than auto-deploy itself can - so auto-deploy can build
# and run the website without root, sudo or the docker group.
#
# Run as root, after install_docker.sh and after the auto-deploy user is created
# (fresh_vps_init.sh does both).
set -euo pipefail
cd "$(dirname "$0")"

DEPLOY_USER=auto-deploy
DEPLOY_UID=1223 # given to auto-deploy in fresh_vps_init.sh (useradd -u 1223)
DEPLOY_HOME=/home/auto-deploy
DOCKER_SOCKET=/run/user/$DEPLOY_UID/docker.sock # where auto-deploy's Docker listens

# Run a command as auto-deploy
as_deploy_user() {
  runuser -u "$DEPLOY_USER" -- "$@"
}

# Manage auto-deploy's own background services (its "systemd user services")
deploy_user_systemctl() {
  systemctl --user --machine="$DEPLOY_USER@" "$@"
}

echo "=== 0. Check that auto-deploy has a range of user ids for its containers ==="
# Containers have their own users (e.g. root, node); rootless Docker maps them to
# this range of ids in /etc/subuid and /etc/subgid. On Debian, useradd adds it.
if ! grep -q "^$DEPLOY_USER:" /etc/subuid || ! grep -q "^$DEPLOY_USER:" /etc/subgid; then
  echo "$DEPLOY_USER has no range in /etc/subuid or /etc/subgid" >&2
  exit 1
fi

echo "=== 1. Let auto-deploy have background services ==="
# Normally a user's services run only while the user is logged in.
# "Linger" keeps them running all the time and starts them when the VPS boots.
loginctl enable-linger "$DEPLOY_USER"
# start auto-deploy's service manager now (and wait until it is up)
systemctl start "user@$DEPLOY_UID.service"

echo "=== 2. Add Docker as a background service of auto-deploy ==="
# the service file is templates/docker-rootless.service - see the comments there
as_deploy_user mkdir -p "$DEPLOY_HOME/.config/systemd/user"
cp templates/docker-rootless.service "$DEPLOY_HOME/.config/systemd/user/docker.service"
chown "$DEPLOY_USER:$DEPLOY_USER" "$DEPLOY_HOME/.config/systemd/user/docker.service"

echo "=== 3. Start Docker now, and at every boot ==="
deploy_user_systemctl daemon-reload # makes systemd read the new service file
deploy_user_systemctl enable --now docker

echo "=== 4. Point auto-deploy's docker command to its own Docker ==="
# Without this, `docker` would look for the root Docker, which is switched off.
# A "docker context" is a saved Docker address (stored in ~/.docker/config.json).
# "|| true": when this script runs again, the context exists already - that's fine.
as_deploy_user docker context create rootless --docker "host=unix://$DOCKER_SOCKET" || true
as_deploy_user docker context use rootless

echo "=== 5. Check that it works ==="
as_deploy_user docker info --format "Docker {{.ServerVersion}} is running as $DEPLOY_USER"
