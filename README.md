# LKS Modul A Linux - Debian 13, VirtualBox

Panduan memasang dan mengecek konfigurasi. Jalankan sebagai **root**, urut dari langkah 1.

`git clone` hanya mengunduh file. Konfigurasi baru terpasang saat skripnya dijalankan dengan `bash`.

## Persiapan VirtualBox
Tiap VM: Debian 13, password root `Skills39!`, dan akun biasa bernama `user` dengan password `Skills39!`.

| VM | Adapter |
|---|---|
| fw | 1: NAT, 2: Internal "lan", 3: Internal "int", 4: Internal "dmz" |
| budi-client | Internal "lan" |
| int-mail | Internal "int" |
| web-lb, web01, web02 | Internal "dmz" |

Cek nama kartu dengan `ip -br a`. Kalau bukan enp0s3, enp0s8, enp0s9, enp0s10, ubah di `00-network.sh` dan `fw/nftables.conf`.

Sudah pernah clone? Cukup `cd ~/Skills39- && git pull`, lalu ulangi skripnya.

## Pasang jaringan

### 1. fw
```
apt update
apt install -y git
git clone https://github.com/alawibro/Skills39-.git
cd Skills39-
bash 00-network.sh fw
bash fw/01-firewall.sh
```

### 2. int-mail
```
ip link set enp0s3 up
ip addr add 10.20.30.254/24 dev enp0s3
ip route replace default via 10.20.30.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apt update
apt install -y git
git clone https://github.com/alawibro/Skills39-.git
cd Skills39-
ip addr flush dev enp0s3
bash 00-network.sh int-mail
```

### 3. web-lb
```
ip link set enp0s3 up
ip addr add 172.16.10.100/24 dev enp0s3
ip route replace default via 172.16.10.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apt update
apt install -y git
git clone https://github.com/alawibro/Skills39-.git
cd Skills39-
ip addr flush dev enp0s3
bash 00-network.sh web-lb
bash web/prepare.sh
```

### 4. web01
```
ip link set enp0s3 up
ip addr add 172.16.10.200/24 dev enp0s3
ip route replace default via 172.16.10.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apt update
apt install -y git
git clone https://github.com/alawibro/Skills39-.git
cd Skills39-
ip addr flush dev enp0s3
bash 00-network.sh web01
bash web/prepare.sh
```

### 5. web02
```
ip link set enp0s3 up
ip addr add 172.16.10.254/24 dev enp0s3
ip route replace default via 172.16.10.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apt update
apt install -y git
git clone https://github.com/alawibro/Skills39-.git
cd Skills39-
ip addr flush dev enp0s3
bash 00-network.sh web02
bash web/prepare.sh
```

### 6. budi-client
```
ip link set enp0s3 up
ip addr add 192.168.1.10/24 dev enp0s3
ip route replace default via 192.168.1.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apt update
apt install -y git
git clone https://github.com/alawibro/Skills39-.git
cd Skills39-
ip addr flush dev enp0s3
bash 00-network.sh budi-client
```

## Pasang layanan

### 7. int-mail
```
cd ~/Skills39-
bash int-mail/01-dns.sh
bash int-mail/02-ldap.sh
bash int-mail/03-ca.sh
bash int-mail/04-kirim-sertifikat.sh
bash int-mail/05-mail.sh
python3 int-mail/tes-mail.py
bash int-mail/06-ansible.sh
```
Kalau ditanya yes/no jawab `yes`. Kalau ditanya password isi `Skills39!`. Jangan reboot `fw` atau web sebelum langkah 12 selesai. `02-ldap.sh` menghapus database LDAP lama lalu mengisinya lagi.

### 8. web01
```
cd ~/Skills39-
bash web/trust-ca.sh
bash web/backend.sh web01
```

### 9. web02
```
cd ~/Skills39-
bash web/trust-ca.sh
bash web/backend.sh web02
```

### 10. web-lb
```
cd ~/Skills39-
bash web/trust-ca.sh
bash web-lb/setup.sh
```

### 11. fw
```
cd ~/Skills39-
bash fw/02-vpn.sh
```

### 12. budi-client
```
cd ~/Skills39-
bash client/setup.sh
```

## Cek konfigurasi

Perintah `is-active` harus menjawab `active`.

| VM | Perintah | Hasil yang benar |
|---|---|---|
| fw | `systemctl is-active nftables openvpn-server@server` | active |
| fw | `ip -br a` | IP sesuai tiap jaringan |
| fw | `nft list ruleset` | aturan firewall muncul |
| int-mail | `systemctl is-active named slapd postfix dovecot apache2` | active |
| int-mail | `dig +short www.gresik.id @127.0.0.1` | 192.168.1.1 |
| int-mail | `ldapsearch -x -LLL -D cn=admin,dc=gresik,dc=id -w 'Skills39!' -b dc=gresik,dc=id 'uid=*' mail` | boaz dan budi muncul |
| int-mail | `python3 ~/Skills39-/int-mail/tes-mail.py` | OK dua arah |
| web01, web02 | `systemctl is-active apache2` | active |
| web01, web02 | `curl http://localhost:8080` | Hello from web01 atau web02 |
| web01, web02 | `id user10` | user10 ada |
| web-lb | `systemctl is-active haproxy` | active |

### budi-client sebelum VPN
```
curl -I https://www.gresik.id            # berhasil
ping -c2 -W2 10.20.30.254                # gagal
curl -m3 http://172.16.10.200:8080       # gagal
```

### budi-client sesudah VPN
```
sudo openvpn --config /etc/openvpn/client/client.ovpn
```
Biarkan jalan, lalu buka terminal kedua:
```
curl -I https://www.int.gresik.id        # ada header via-proxy
curl https://www.int.gresik.id           # ulangi: web01 dan web02 bergantian
curl http://ansible.gresik.id
```
Webmail: https://int-mail.gresik.id , login `budi` atau `boaz`.

## Bersihkan history & log (opsional, semua VM)

Jalankan di VM mana pun (sebagai root) kalau mau mereset environment sebelum snapshot, atau membersihkan jejak latihan.

### Bash history
```
history -c
history -w
> ~/.bash_history
for f in /root/.bash_history /home/*/.bash_history; do
  [ -f "$f" ] && : > "$f"
done
```

Supaya history tidak tersimpan lagi di sesi berikutnya:
```
unset HISTFILE
export HISTSIZE=0
export HISTFILESIZE=0
```

### Log sistem (journald & rsyslog)
```
journalctl --vacuum-time=1s
# atau batasi ukuran
journalctl --vacuum-size=10M

for f in /var/log/syslog /var/log/auth.log /var/log/daemon.log /var/log/kern.log; do
  [ -f "$f" ] && : > "$f"
done
```

### Log login (wtmp, btmp, lastlog)
```
: > /var/log/wtmp
: > /var/log/btmp
: > /var/log/lastlog
```

### Cache & file temporer
```
apt clean
rm -rf /tmp/* /var/tmp/*
```

### Editor
```
rm -f ~/.viminfo ~/.nano_history
```

> Catatan: menghapus `wtmp`/`btmp`/log auth membuat `last`/`lastb` kosong, jadi jangan lakukan ini di VM yang masih mau dicek juri log login-nya. Cocok dipakai di VM latihan yang mau direset/snapshot ulang, bukan di VM yang sedang dinilai.

## Tafsiran atas soal
- `int-mail` diizinkan SSH ke DMZ. Soal tidak menyebutnya di bagian firewall, tetapi Ansible di bagian 1.5 membutuhkannya.
- Web server DMZ memakai DNS 8.8.8.8, karena soal tidak mengizinkan DMZ mengakses DNS di INT.
- `PermitRootLogin yes` hanya untuk lab.
