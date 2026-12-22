#!/bin/bash
## Sets up rootless Docker for the auto-deploy user: the docker daemon runs as
## auto-deploy (not as root), as a systemd user service which also starts at boot.
## Must be run as root, after install_docker.sh and after the auto-deploy user
## exists (fresh_vps_init.sh does that). Can be run again.
set -euo pipefail

DEPLOY_USER=auto-deploy
DEPLOY_UID=$(id -u "$DEPLOY_USER")
DEPLOY_HOME=$(getent passwd "$DEPLOY_USER" | cut -d: -f6)
## Debian installs the rootless scripts here, outside of $PATH
ROOTLESS_DIR=/usr/share/docker.io/contrib

echo "=== 1. Subordinate user/group ids for $DEPLOY_USER (the ids its containers run as) ==="
## useradd normally adds them; if not, take the next free range after other users' ranges
for f in /etc/subuid /etc/subgid; do
  touch "$f"
  if ! grep -q "^$DEPLOY_USER:" "$f"; then
    start=$(awk -F: 'BEGIN { m = 100000 } { if ($2 + $3 > m) m = $2 + $3 } END { print m }' "$f")
    echo "$DEPLOY_USER:$start:65536" >> "$f"
  fi
  grep "^$DEPLOY_USER:" "$f"
done

echo "=== 2. Let $DEPLOY_USER's services run without anyone logged in (and start at boot) ==="
loginctl enable-linger "$DEPLOY_USER"
## wait until the user's systemd instance and its D-Bus are up
for _ in $(seq 1 30); do
  [ -S "/run/user/$DEPLOY_UID/bus" ] && break
  sleep 1
done

echo "=== 3. systemd user service for the rootless docker daemon ==="
## The same service dockerd-rootless-setuptool.sh would create. Debian's copy of that
## tool can't be used as it is: it looks for the docker command in its own directory
## ($ROOTLESS_DIR), where Debian doesn't install it, so it stops half-way.
UNIT_DIR="$DEPLOY_HOME/.config/systemd/user"
install -d -o "$DEPLOY_USER" -g "$DEPLOY_USER" "$DEPLOY_HOME/.config" "$DEPLOY_HOME/.config/systemd" "$UNIT_DIR"
cat > "$UNIT_DIR/docker.service" <<EOF
[Unit]
Description=Docker Application Container Engine (Rootless)
Documentation=https://docs.docker.com/go/rootless/

[Service]
Environment=PATH=$ROOTLESS_DIR:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
ExecStart=$ROOTLESS_DIR/dockerd-rootless.sh
ExecReload=/bin/kill -s HUP \$MAINPID
TimeoutSec=0
RestartSec=2
Restart=always
StartLimitBurst=3
StartLimitInterval=60s
LimitNOFILE=infinity
LimitNPROC=infinity
LimitCORE=infinity
TasksMax=infinity
Delegate=yes
Type=notify
NotifyAccess=all
KillMode=mixed

[Install]
WantedBy=default.target
EOF
chown "$DEPLOY_USER:$DEPLOY_USER" "$UNIT_DIR/docker.service"

echo "=== 4. Start it now and at every boot ==="
systemctl --user --machine="$DEPLOY_USER@" daemon-reload
systemctl --user --machine="$DEPLOY_USER@" enable --now docker.service

echo "=== 5. Check that the rootless daemon answers ==="
runuser -u "$DEPLOY_USER" -- env DOCKER_HOST="unix:///run/user/$DEPLOY_UID/docker.sock" \
  docker version --format 'Docker {{.Server.Version}} running rootless as '"$DEPLOY_USER"
