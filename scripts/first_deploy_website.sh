#!/usr/bin/env bash
## Usage (as root): first_deploy_website.sh <branch>    e.g. first_deploy_website.sh docker-deployment
## Clones <branch> (the production branch) into /home/auto-deploy/takaiwebsite and
## starts the website. Everything runs as the auto-deploy user, so the files and
## the container belong to auto-deploy.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <branch>    e.g. $0 docker-deployment" >&2
  exit 1
fi
BRANCH=$1

if [ "$(id -u)" -ne 0 ]; then
  echo "Run this as root - it switches to auto-deploy by itself" >&2
  exit 1
fi

## Run a command as auto-deploy
as_auto_deploy() {
  runuser -u auto-deploy -- "$@"
}

## work in auto-deploy's home (auto-deploy can't read root's directories)
cd /home/auto-deploy

echo "=== 1. Clone the $BRANCH branch into /home/auto-deploy/takaiwebsite ==="
## remove an old copy as root, so it goes away whoever owns it (e.g. after a run with sudo)
rm -rf /home/auto-deploy/takaiwebsite
## --branch, because GitHub's default branch (main) doesn't have the deploy scripts
as_auto_deploy git clone --branch "$BRANCH" https://github.com/HNTA-Club/takaiwebsite.git /home/auto-deploy/takaiwebsite

echo "=== 2. Build and start the website ==="
as_auto_deploy /home/auto-deploy/takaiwebsite/scripts/deploy_website.sh "$BRANCH"
