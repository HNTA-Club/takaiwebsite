#!/usr/bin/env bash
set -euo pipefail
USED_BRANCH=docker-deployment


cd /home/auto-deploy/takaiwebsite

echo "=== 0. Clone the repository with new changes ==="
git pull
git switch $USED_BRANCH

echo "=== 1. Building image in background (old container stays live) ==="
docker compose build web

echo "=== 2. Recreating container instantly ==="
docker compose up -d --no-deps web

echo "=== 3. Cleaning up old images ==="
docker image prune -f
