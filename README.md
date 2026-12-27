# LKS Modul A Linux - Debian 13, VirtualBox

## Adapter VirtualBox
| VM | Adapter |
|---|---|
| fw | 1: NAT, 2: Internal "lan", 3: Internal "int", 4: Internal "dmz" |
| budi-client | Internal "lan" |
| int-mail | Internal "int" |
| web-lb, web01, web02 | Internal "dmz" |

Cek nama kartu dengan `ip -br a`. Kalau bukan enp0s3/8/9/10, ubah di `00-network.sh` dan `fw/nftables.conf`.

**Penting:** tiap VM harus punya akun biasa bernama `user` dengan password `Skills39!`, dibuat saat instal Debian. Langkah 7 dan 14 menyalin sertifikat lewat akun itu.

## Urutan sebagai root
Kerjakan `fw` dulu, adapter NAT-nya biasanya sudah dapat internet: `apt install -y git && git clone https://github.com/alawibro/Skills39-.git && cd Skills39-`.

VM lain **belum punya jaringan**, jadi setelah `fw/01-firewall.sh` selesai, ketik ini dulu di tiap VM
ganti IP dan gateway sesuai VM, baru clone:
```
ip link set enp0s3 up
ip addr add 10.20.30.254/24 dev enp0s3
ip route add default via 10.20.30.1
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apt update && apt install -y git && git clone https://github.com/alawibro/Skills39-.git && cd Skills39-
```
| VM | IP | Gateway |
|---|---|---|
| int-mail | 10.20.30.254/24 | 10.20.30.1 |
| web-lb | 172.16.10.100/24 | 172.16.10.1 |
| web01 | 172.16.10.200/24 | 172.16.10.1 |
| web02 | 172.16.10.254/24 | 172.16.10.1 |
| budi-client | 192.168.1.10/24 | 192.168.1.1 |

Repo private: saat clone, GitHub meminta token, bukan password akun.
Kalau `fw` di-reboot, isi `/tmp` hilang: jalankan ulang langkah 7 sebelum langkah 13 dan 14.

| No | VM | Perintah |
|---|---|---|
| 1 | fw | `bash 00-network.sh fw` lalu `bash fw/01-firewall.sh` |
| 2 | semua VM lain | `bash 00-network.sh <nama>` |
| 3 | web-lb, web01, web02 | `bash web/prepare.sh` |
| 4 | int-mail | `bash int-mail/01-dns.sh` |
| 5 | int-mail | `bash int-mail/02-ldap.sh` |
| 6 | int-mail | `bash int-mail/03-ca.sh` |
| 7 | int-mail | `bash int-mail/04-kirim-sertifikat.sh` |
| 8 | int-mail | `bash int-mail/05-mail.sh` lalu `python3 int-mail/tes-mail.py` |
| 9 | int-mail | `bash int-mail/06-ansible.sh` |
| 10 | web-lb, web01, web02 | `bash web/trust-ca.sh` |
| 11 | web01 / web02 | `bash web/backend.sh web01` / `bash web/backend.sh web02` |
| 12 | web-lb | `bash web-lb/setup.sh` |
| 13 | fw | `bash fw/02-vpn.sh` |
| 14 | budi-client | `bash client/setup.sh` |

`02-ldap.sh` menghapus database LDAP lama lalu mengisi ulang.

## Cek akhir di budi-client
Sebelum VPN:
```
curl -I https://www.gresik.id            # berhasil
ping -c2 -W2 10.20.30.254                # gagal
curl -m3 http://172.16.10.200:8080       # gagal
```
Sesudah VPN, jalankan `sudo openvpn --config /etc/openvpn/client/client.ovpn` lalu buka terminal kedua:
```
curl -I https://www.int.gresik.id        # ada header via-proxy
curl -s https://www.int.gresik.id        # ulangi: web01 / web02 bergantian
curl http://ansible.gresik.id
```
Webmail: https://int-mail.gresik.id , login `budi` atau `boaz`.

## Tafsiran atas soal
- `int-mail` diizinkan SSH ke DMZ. Soal tidak menyebutnya di bagian firewall, tetapi Ansible, 1.5 butuh.
- Web server DMZ memakai DNS 8.8.8.8, karena soal tidak mengizinkan DMZ mengakses DNS di INT.
- `PermitRootLogin yes` hanya untuk lab.
