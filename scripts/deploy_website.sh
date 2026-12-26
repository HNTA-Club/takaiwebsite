#!/usr/bin/env bash
set -euo pipefail
## Usage: deploy_website.sh [branch]
## The GitHub workflow (.github/workflows/deploy.yml) passes the branch to deploy.
## Run by hand without an argument, DEFAULT_BRANCH is deployed
## (keep it the same as the branch in .github/workflows/deploy.yml).
## Until docker-deployment is merged into main, run it as: deploy_website.sh docker-deployment
DEFAULT_BRANCH=main

USED_BRANCH=${1:-$DEFAULT_BRANCH}

## Docker runs rootless as this user (see setup_docker_rootless.sh) - use that daemon
export DOCKER_HOST="unix:///run/user/$(id -u)/docker.sock"

cd /home/auto-deploy/takaiwebsite

echo "=== 0. Fetch new changes and move to the newest commit of $USED_BRANCH ==="
git fetch origin
## -B (re)creates the local branch at origin's commit, so this works even after a force-push
git checkout -B "$USED_BRANCH" "origin/$USED_BRANCH"

echo "=== 1. Building image in background (old container stays live) ==="
## keep the image that runs now, to go back to it if the new one doesn't work
## (|| true: on the very first deploy there is no image yet)
docker tag takaiwebsite-web takaiwebsite-web:previous || true
docker compose build web

echo "=== 2. Recreating container and waiting until the website answers ==="
## --wait: wait for the healthcheck in docker-compose.yml (at most 120s)
if ! docker compose up -d --wait --wait-timeout 120 --no-deps web; then
  echo "!!! The new version doesn't answer - going back to the previous one" >&2
  docker tag takaiwebsite-web:previous takaiwebsite-web
  docker compose up -d --no-deps web
  ## the deploy still failed: the GitHub run turns red
  exit 1
fi

echo "=== 3. Cleaning up old images (only reached when the new version works) ==="
docker image prune -f
