#!/bin/bash
# Jalankan setelah int-mail/04-kirim-sertifikat.sh
set -e
cd "$(dirname "$0")"
apt update && apt install -y openvpn ca-certificates
id budi >/dev/null 2>&1 || useradd -m -s /bin/bash budi
echo 'budi:Skills39!' | chpasswd

install -m 644 /tmp/ca.pem  /etc/openvpn/server/ca.pem
install -m 644 /tmp/vpn.pem /etc/openvpn/server/vpn.pem
install -m 600 /tmp/vpn.key /etc/openvpn/server/vpn.key
rm -f /tmp/vpn.key
cp /tmp/ca.pem /usr/local/share/ca-certificates/gresik-root-ca.crt
update-ca-certificates

cp server.conf /etc/openvpn/server/server.conf
systemctl enable openvpn-server@server
systemctl restart openvpn-server@server
sleep 2
systemctl --no-pager status openvpn-server@server | head -5
