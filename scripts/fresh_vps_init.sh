#!/bin/bash
## Stop at the first failing command, so a failed step (e.g. certbot) is not silently skipped
set -euo pipefail

DOMAINNAME=takai.fi
## export, so that apt (started by this script and by install_docker.sh) sees it and never asks questions
export DEBIAN_FRONTEND=noninteractive

## Run the other commands from the directory script exists inside of
cd "$(dirname "$0")"

## Run installer for docker (also runs apt update under the hood)
./install_docker.sh

## stop and remove not needed software (conflicting with nginx)
## (|| true - on a VPS without apache there is nothing to stop, which is fine)
systemctl stop apache2 || true
apt remove apache2 -y

## install the other needed software
apt install nginx certbot git -y

## Let's configure nginx from a template
sed 's/{{DOMAINNAME}}/'$DOMAINNAME'/g' templates/nginx > /etc/nginx/sites-enabled/takaiwebsite

## Now we are going to request for the certificate, for than we need to stop nginx
systemctl stop nginx
## then do ask for certificate - one certificate for both takai.fi and www.takai.fi
## (--expand: if a takai.fi certificate already exists, www is added to it instead of making a second one)
certbot certonly --standalone -d $DOMAINNAME -d www.$DOMAINNAME --expand --agree-tos -n
## and enable back nginx
systemctl start nginx
## install the systemd timer which renews the certificate every midnight
./install_cert_renewal_timer.sh

## Create auto-deploy user (skipped if it already exists, so the script can be re-run)
id -u auto-deploy > /dev/null 2>&1 || useradd -u 1223 -m -d /home/auto-deploy auto-deploy
## Docker runs as auto-deploy itself (rootless) - the user is not in the docker group,
## which would give it the root docker daemon, and that is as much as root
./setup_docker_rootless.sh

## Generate keys for the deployment
rm -rf /home/auto-deploy/keys/ 2> /dev/null
mkdir /home/auto-deploy/keys/
ssh-keygen -t rsa -b 8192 -f /home/auto-deploy/keys/main -C auto-deploy -N ""
mkdir -p /home/auto-deploy/.ssh
cat /home/auto-deploy/keys/main.pub >> /home/auto-deploy/.ssh/authorized_keys
