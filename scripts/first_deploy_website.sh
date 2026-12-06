#!/usr/bin/env bash
set -euo pipefail

USED_BRANCH=docker-deployment


cd /home/auto-deploy/

echo "=== 0.1 Clone the repository for the first time ==="
rm -rf /home/auto-deploy/takaiwebsite 2> /dev/null
git clone https://github.com/HNTA-Club/takaiwebsite.git


cd /home/auto-deploy/takaiwebsite
echo "=== 0.2 Run the script which creates the container ==="
git switch $USED_BRANCH
/home/auto-deploy/takaiwebsite/scripts/deploy_website.sh
