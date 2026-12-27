#!/bin/bash
# Jalankan setelah int-mail/04-kirim-sertifikat.sh
set -e
cd "$(dirname "$0")"
apt update && apt install -y haproxy
install -d -m 700 /etc/haproxy/certs
(umask 077; cat /tmp/web.pem /tmp/web.key > /etc/haproxy/certs/web.pem)
rm -f /tmp/web.key
cp haproxy.cfg /etc/haproxy/haproxy.cfg
haproxy -c -f /etc/haproxy/haproxy.cfg
systemctl enable haproxy
systemctl restart haproxy
