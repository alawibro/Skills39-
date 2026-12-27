#!/bin/bash
# Jalankan di web-lb, web01, web02
set -e
apt update && apt install -y openssh-server python3 ca-certificates
# khusus lab: Ansible dan ssh-copy-id login sebagai root
echo "PermitRootLogin yes" > /etc/ssh/sshd_config.d/10-lks.conf
systemctl restart ssh
