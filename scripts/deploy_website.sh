#!/usr/bin/env bash
set -euo pipefail
USED_BRANCH=docker-deployment


cd /home/auto-deploy/takaiwebsite

echo "=== 0. Fetch new changes and move to the newest commit of $USED_BRANCH ==="
git fetch origin
## -B (re)creates the local branch at origin's commit, so this works even after a force-push
git checkout -B "$USED_BRANCH" "origin/$USED_BRANCH"

echo "=== 1. Building image in background (old container stays live) ==="
docker compose build web

echo "=== 2. Recreating container instantly ==="
docker compose up -d --no-deps web

echo "=== 3. Cleaning up old images ==="
docker image prune -f
