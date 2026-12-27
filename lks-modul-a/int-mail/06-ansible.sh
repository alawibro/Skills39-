#!/bin/bash
# Syarat: web02 sudah menjalankan web/prepare.sh
set -e
cd "$(dirname "$0")"
apt update && apt install -y ansible openssh-client python3-passlib
mkdir -p /opt/ansible
cp ansible/inventory.ini ansible/*.yaml /opt/ansible/
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519
ssh-copy-id root@172.16.10.254
cd /opt/ansible
ansible -i inventory.ini web -m ping
ansible-playbook -i inventory.ini 01-users.yaml
ansible-playbook -i inventory.ini 02-web.yaml
