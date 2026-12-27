#!/bin/bash
# Jalankan setelah fw/02-vpn.sh
set -e
cd "$(dirname "$0")"
apt update && apt install -y openvpn sudo openssh-client curl bind9-dnsutils ca-certificates

id budi >/dev/null 2>&1 || useradd -m -s /bin/bash -c "Budi Sudarsono" budi
echo 'budi:Skills39!' | chpasswd
echo 'budi ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/budi
chmod 440 /etc/sudoers.d/budi
visudo -cf /etc/sudoers.d/budi

scp user@192.168.1.1:/tmp/ca.pem /tmp/ca.pem
cp /tmp/ca.pem /usr/local/share/ca-certificates/gresik-root-ca.crt
update-ca-certificates

install -d /etc/openvpn/client /etc/openvpn/auth
install -m 644 /tmp/ca.pem  /etc/openvpn/client/ca.pem
install -m 644 client.ovpn  /etc/openvpn/client/client.ovpn
install -m 755 dns-up.sh dns-down.sh /etc/openvpn/client/
(umask 077; printf 'budi\nSkills39!\n' > /etc/openvpn/auth/user.txt)

# Firefox punya penyimpanan sertifikat sendiri
install -d /etc/firefox/policies
echo '{"policies":{"Certificates":{"Install":["/usr/local/share/ca-certificates/gresik-root-ca.crt"]}}}' \
  > /etc/firefox/policies/policies.json

printf 'nameserver 192.168.1.1\n' > /etc/resolv.conf
dig +short www.gresik.id
curl -sI https://www.gresik.id | head -5
