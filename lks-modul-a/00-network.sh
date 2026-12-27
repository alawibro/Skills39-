#!/bin/bash
# Pakai: bash 00-network.sh fw|int-mail|web-lb|web01|web02|budi-client
# Cek dulu nama kartu jaringan: ip -br a   (ubah variabel di bawah kalau beda)
set -e
WAN=enp0s3; LAN=enp0s8; INT=enp0s9; DMZ=enp0s10   # khusus fw
NIC=${NIC:-enp0s3}                                # host selain fw
ROLE=$1
case $ROLE in
  fw|int-mail|web-lb|web01|web02|budi-client) ;;
  *) echo "Pakai: $0 fw|int-mail|web-lb|web01|web02|budi-client"; exit 1;;
esac
cp -n /etc/network/interfaces /etc/network/interfaces.bak 2>/dev/null || true

satu_nic() {   # $1=alamat  $2=gateway
cat > /etc/network/interfaces <<EOT
auto lo
iface lo inet loopback

auto $NIC
iface $NIC inet static
    address $1
    gateway $2
EOT
}

case $ROLE in
  fw)
cat > /etc/network/interfaces <<EOT
auto lo
iface lo inet loopback

auto $WAN
iface $WAN inet dhcp

auto $LAN
iface $LAN inet static
    address 192.168.1.1/24

auto $INT
iface $INT inet static
    address 10.20.30.1/24

auto $DMZ
iface $DMZ inet static
    address 172.16.10.1/24
EOT
  ;;
  int-mail)    satu_nic 10.20.30.254/24 10.20.30.1 ;;
  web-lb)      satu_nic 172.16.10.100/24 172.16.10.1 ;;
  web01)       satu_nic 172.16.10.200/24 172.16.10.1 ;;
  web02)       satu_nic 172.16.10.254/24 172.16.10.1 ;;
  budi-client) satu_nic 192.168.1.10/24 192.168.1.1 ;;
esac

hostnamectl set-hostname "$ROLE"
timedatectl set-timezone Asia/Jakarta
sed -i '/^127\.0\.1\.1/d' /etc/hosts
echo "127.0.1.1 $ROLE.gresik.id $ROLE" >> /etc/hosts
systemctl restart networking
# DNS sementara supaya apt bisa jalan (fw memakai DNS dari DHCP)
[ "$ROLE" = fw ] || echo "nameserver 8.8.8.8" > /etc/resolv.conf
ip -br a
