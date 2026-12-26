#!/usr/bin/env bash
## Installs a systemd timer that runs `certbot renew` every midnight.
##
## The certificate was obtained with `certbot --standalone`, which needs port 80,
## so nginx has to be stopped for the renewal. The pre/post hooks are only run
## when a certificate is actually due for renewal - on all other nights certbot
## does nothing and nginx keeps running.
set -euo pipefail

SERVICE_NAME=takai-cert-renew
UNIT_DIR=/etc/systemd/system

if [[ $EUID -ne 0 ]]; then
  echo "This script must be run as root" >&2
  exit 1
fi

CERTBOT=$(command -v certbot) || {
  echo "certbot is not installed" >&2
  exit 1
}

echo "=== 1. Writing $UNIT_DIR/$SERVICE_NAME.service ==="
cat > "$UNIT_DIR/$SERVICE_NAME.service" <<EOF
[Unit]
Description=Renew Let's Encrypt certificates (stops nginx only when a renewal is due)
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=$CERTBOT renew --quiet --pre-hook "systemctl stop nginx" --post-hook "systemctl start nginx"
EOF

echo "=== 2. Writing $UNIT_DIR/$SERVICE_NAME.timer ==="
cat > "$UNIT_DIR/$SERVICE_NAME.timer" <<EOF
[Unit]
Description=Run certificate renewal every midnight

[Timer]
OnCalendar=*-*-* 00:00:00
## If the machine was off at midnight, run the renewal right after boot
Persistent=true

[Install]
WantedBy=timers.target
EOF

echo "=== 3. Disabling the timer shipped with the certbot package ==="
## It runs `certbot renew` without the hooks, which fails while nginx holds port 80
systemctl disable --now certbot.timer 2> /dev/null || true

echo "=== 4. Enabling $SERVICE_NAME.timer ==="
systemctl daemon-reload
systemctl enable --now "$SERVICE_NAME.timer"

systemctl list-timers "$SERVICE_NAME.timer" --no-pager

echo
echo "Done. To test the whole renewal (stops nginx for a few seconds), run:"
echo "  certbot renew --dry-run --pre-hook 'systemctl stop nginx' --post-hook 'systemctl start nginx'"
