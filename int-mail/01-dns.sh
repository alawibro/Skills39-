#!/bin/bash
set -e
cd "$(dirname "$0")"
apt update && apt install -y bind9 bind9-utils bind9-dnsutils openssh-server
cp bind/named.conf.options bind/named.conf.local /etc/bind/
cp bind/db.gresik.id bind/db.10.20.30 bind/db.172.16.10 /etc/bind/
named-checkconf -z
systemctl enable named
systemctl restart named
printf 'search gresik.id\nnameserver 127.0.0.1\n' > /etc/resolv.conf
sleep 2
for n in www fw int-mail web-lb web01 web02 ansible ldap www.int; do
  echo "$n -> $(dig +short @127.0.0.1 $n.gresik.id | tr '\n' ' ')"
done
dig +short @127.0.0.1 -x 172.16.10.100
