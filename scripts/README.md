## Introduction

Before You deploy the website, you need to initialize the VPS. It has to run Debian 13 (trixie) or newer.
To do so:

- login as a root to the machine
- clone the repo to some directory (only to use the scripts)
- run the _fresh_vps_init.sh_ script (make sure, you have unlocked ports 80 and 443 - HTTPS certificates depend on those)

When the script finished:

- copy the /home/auto-deploy/keys/main (a private key of the autodeploy user)
- reboot the machine
- login as root again, and run `scripts/first_deploy_website.sh main` (the production branch - `docker-deployment` until it is merged into _main_) from the same clone - it switches to _auto-deploy_ by itself, clones that branch into _/home/auto-deploy/takaiwebsite_ and starts the website there

Congratulations, website should be up.

## Docker

Docker is installed only from the Debian repository (_install_docker.sh_), so it gets security updates with the rest of the system.
It runs rootless: the docker daemon runs as the _auto-deploy_ user, as its systemd user service (_setup_docker_rootless.sh_ sets that up), and the system-wide docker daemon, which would run as root, is switched off.
_auto-deploy_ has no root access - it is not in the _docker_ group and has no sudo.
It still runs all docker commands itself, against its own daemon - no root needed for that.

Because of that, the container's network (_10.63.192.128/30_ in _docker-compose.yml_) lives in _auto-deploy_'s own network namespace, which the host can't reach.
The container publishes the website on `127.0.0.1:3000` (only reachable on the VPS itself), and nginx forwards to that.

Every deploy waits until the new container answers (the healthcheck in _docker-compose.yml_ asks for the front page).
If it doesn't answer within 2 minutes, the deploy fails - the GitHub run turns red - and the previous version is started again, so the website stays up.
`docker ps` shows `(healthy)` next to a working container.

Logged in as _auto-deploy_ (by hand or over ssh), docker works as usual:

```
# rebuild the image and rerun the container (what every automatic deploy does)
~/takaiwebsite/scripts/deploy_website.sh

# or the same by hand, without fetching new changes
cd ~/takaiwebsite && docker compose up -d --build web

# look around
docker ps
docker compose logs web
systemctl --user status docker
```

## Changing the production branch

The production branch is _main_. Until _docker-deployment_ is merged into _main_, pushes to _docker-deployment_ are deployed too.
After the merge, delete _docker-deployment_ on GitHub and remove it from _.github/workflows/deploy.yml_ (`on.push.branches` and `if:`).

The production branch is set in three places, keep them the same:

- `on.push.branches` in _.github/workflows/deploy.yml_ - used by the automatic deploys, the workflow passes it to _deploy_website.sh_
- `if:` of the deploy job in _.github/workflows/deploy.yml_ - stops the "Run workflow" button from deploying other branches
- `DEFAULT_BRANCH` in _scripts/deploy_website.sh_ - used when the scripts are run by hand without a branch argument

Every branch has its own copy of the workflow file, and a push uses the copy from the pushed branch.
So when another branch becomes the production branch, change the workflow file on that branch, and stop pushing to the old one.

## Certificate renewal

The certificate covers both _takai.fi_ and _www.takai.fi_, nginx redirects _www.takai.fi_ (and plain http) to _https://takai.fi_.
On a VPS which was initialized before _www_ was added, run once as root:

```
systemctl stop nginx
certbot certonly --standalone -d takai.fi -d www.takai.fi --expand --agree-tos -n
systemctl start nginx
sed 's/{{DOMAINNAME}}/takai.fi/g' /home/auto-deploy/takaiwebsite/scripts/templates/nginx > /etc/nginx/sites-enabled/takaiwebsite
nginx -t && systemctl reload nginx
```

_fresh_vps_init.sh_ installs a systemd timer (_takai-cert-renew.timer_) which runs `certbot renew` every midnight.
Nginx is stopped only when the certificate is actually due for renewal (certbot needs port 80 for that), on other nights nothing happens.
On a VPS which was initialized before this was added, run _scripts/install_cert_renewal_timer.sh_ once as root.
Check the timer with `systemctl list-timers takai-cert-renew.timer`.

## Preparing the autodeployment

- test the _deploy_website.sh_ by manually running it.
  - It should build Your docker image and run it
  - You should be able to preview the website on the VPS, e.g. `curl http://127.0.0.1:3000`
- prepare the _ssh_ environment in github, and add two variables - _SSH_USER_ (in our case _auto-deploy_), _SSH_HOST_ and one secret, _KEY_ (private key of _auto-deploy_ user).
- Take a look at workflow file - _.github/workflows/deploy.yml_, You can find example in this document. It already exists in the repo, but modify it if needed.

## Example deploy.yml

The following example executes _/home/auto-deploy/takaiwebsite/scripts/deploy_website.sh <branch>_ EVERY time someone pushes the changes to the production branch.
To deploy again without pushing, open the _Actions_ tab on GitHub, choose _Deploy at VPS_ and press _Run workflow_ (with the production branch selected - other branches are skipped).
GitHub shows that button only when the workflow file is on _main_ (the repository's default branch), so it appears after the merge.
Deploys never run at the same time - a push during a running deploy waits until it has finished.
The environment _ssh_ should be created in github repo settings, and variables _SSH_USER_, _SSH_HOST_ have to be set, as well as secret _KEY_, that github can use to access the VPS - in order to execute deployment script.

```
name: Deploy at VPS

on:
  push:
    branches:
      - main
      - docker-deployment
  workflow_dispatch:

concurrency:
  group: deploy-vps
  cancel-in-progress: false

jobs:
  deploy:
    if: github.ref_name == 'main' || github.ref_name == 'docker-deployment'
    runs-on: ubuntu-latest
    environment: ssh
    steps:
      - name: Run script on server
        env:
          BRANCH: ${{ github.ref_name }}
        run: |
          mkdir -p ~/.ssh
          echo "${{ secrets.KEY }}" > ~/.ssh/key
          chmod 600 ~/.ssh/key
          ssh -i ~/.ssh/key -o StrictHostKeyChecking=accept-new \
            "${{ vars.SSH_USER }}@${{ vars.SSH_HOST }}" \
            "/home/${{ vars.SSH_USER }}/takaiwebsite/scripts/deploy_website.sh $BRANCH"
```

This file is already part of the repo, the description just acknowledges it's role
