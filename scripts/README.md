## Introduction

Before You deploy the website, you need to initialize the VPS.
To do so:
- login as a root to the machine
- clone the repo to some directory (only to use the scripts)
- run the *fresh_vps_init.sh* script (make sure, you have unlocked ports 80 and 443 - HTTPS certificates depend on those)
When the script finished:
- copy the /home/auto-deploy/keys/main (a private key of the autodeploy user)
- reboot the machine
- login as the *auto-deploy*
- clone the repo, and run the *scripts/first_deploy_website.sh*
Congratulations, website should be up.
To keep it in line with the repository, set production branch name (env *USED_BRANCH*) in *deploy_website.sh* script.

## Certificate renewal
*fresh_vps_init.sh* installs a systemd timer (*takai-cert-renew.timer*) which runs `certbot renew` every midnight.
Nginx is stopped only when the certificate is actually due for renewal (certbot needs port 80 for that), on other nights nothing happens.
On a VPS which was initialized before this was added, run *scripts/install_cert_renewal_timer.sh* once as root.
Check the timer with `systemctl list-timers takai-cert-renew.timer`.

## Preparing the autodeployment
- test the _deploy_website.sh_ by manually running it.
  - It should build Your docker image and run it
  - You should be able to preview the website on http://10.63.192.130:3000
- prepare the _ssh_ environment in github, and add two variables - _SSH_USER_ (in our case *auto-deploy*), _SSH_HOST_ and one secret, _KEY_ (private key of *auto-deploy* user).
- Take a look at workflow file - _.github/workflows/deploy.yml_, You can find example in this document. It already exists in the repo, but modify it if needed.

## Example deploy.yml

The following example, executes the _/home/auto-deploy/deploy_website.sh_, EVERY time someone pushes the changes to the repo.
The environment _ssh_ should be created in github repo settings, and variables _SSH_USER_, _SSH_HOST_ have to be set, as well as secret _KEY_, that github can use to access the VPS - in order to execute deployment script.

```
on:
  push:
    branches:
      - docker-deployment

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: ssh
    steps:
      - name: Run script on server
        run: |
          mkdir -p ~/.ssh
          echo "${{ secrets.KEY }}" > ~/.ssh/key
          chmod 600 ~/.ssh/key
          ssh -i ~/.ssh/key -o StrictHostKeyChecking=accept-new \
            "${{ vars.SSH_USER }}@${{ vars.SSH_HOST }}" \
            "/home/${{ vars.SSH_USER }}/scripts/deploy_website.sh"
```

This file is already part of the repo, the description just acknowledges it's role
