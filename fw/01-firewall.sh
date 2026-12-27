#!/bin/bash
set -e
cd "$(dirname "$0")"
apt update && apt install -y nftables openssh-server
echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/99-forward.conf
sysctl --system >/dev/null
nft -c -f nftables.conf
cp nftables.conf /etc/nftables.conf
systemctl enable --now ssh
systemctl enable nftables
systemctl restart nftables
nft list ruleset
