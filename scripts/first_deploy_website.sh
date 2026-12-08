#!/usr/bin/env bash
set -euo pipefail
## Usage: first_deploy_website.sh [branch]
## Without a branch, DEFAULT_BRANCH from deploy_website.sh is deployed.

cd /home/auto-deploy/

echo "=== 0.1 Clone the repository for the first time ==="
rm -rf /home/auto-deploy/takaiwebsite 2> /dev/null
git clone https://github.com/HNTA-Club/takaiwebsite.git


cd /home/auto-deploy/takaiwebsite
echo "=== 0.2 Run the script which creates the container ==="
## deploy_website.sh switches to the branch itself ("$@" passes on the branch, if one was given)
/home/auto-deploy/takaiwebsite/scripts/deploy_website.sh "$@"
