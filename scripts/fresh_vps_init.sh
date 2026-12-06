#!/bin/bash
DOMAINNAME=takai.rd.tuni.fi
DEBIAN_FRONTEND=noninteractive

## Run installer for docker (also does update and upgrade under the hood)
./install_docker.sh

## install the other needed software
apt install nginx certbot git

## stop and remove not needed software (conflicting with nginx)
systemctl stop apache2
apt remove apache2 -y

## Let's configure nginx from a template
sed 's/{{DOMAINNAME}}/'$DOMAINNAME'/g' templates/nginx > /etc/nginx/sites-enabled/takaiwebsite

## Now we are going to request for the certificate, for than we need to stop nginx
systemctl stop nginx
## then do ask for certificate
certbot certonly --standalone -d $DOMAINNAME --agree-tos -n
## and enable back nginx
systemctl start nginx

## Create auto-deploy user
useradd -u 1223 -m -d /home/auto-deploy auto-deploy

## Generate keys for the deployment
rm -rf /home/auto-deploy/keys/ 2> /dev/null
mkdir /home/auto-deploy/keys/
ssh-keygen -t rsa -b 8192 -f /home/auto-deploy/keys/main -C auto-deploy -N ""
mkdir -p /home/auto-deploy/.ssh
cat /home/auto-deploy/keys/main.pub >> /home/auto-deploy/.ssh/authorized_keys
