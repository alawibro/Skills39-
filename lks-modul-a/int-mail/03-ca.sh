#!/bin/bash
set -e
apt install -y openssl ca-certificates
D=/opt/grading/ca; K=$D/private
mkdir -p $K; chmod 700 $K
if [ ! -f $D/ca.pem ]; then
  openssl req -x509 -newkey rsa:4096 -nodes -sha256 -days 3650 \
    -keyout $K/ca.key -out $D/ca.pem \
    -subj "/C=ID/ST=Jawa Timur/O=Gresik Digital Nusantara/CN=Gresik Root CA" \
    -addext "basicConstraints=critical,CA:TRUE" \
    -addext "keyUsage=critical,keyCertSign,cRLSign"
fi

buat() {   # $1=nama  $2=CN  $3=SAN
  openssl req -new -newkey rsa:2048 -nodes -keyout $K/$1.key -out $K/$1.csr -subj "/CN=$2"
  openssl x509 -req -in $K/$1.csr -CA $D/ca.pem -CAkey $K/ca.key -CAcreateserial \
    -days 825 -sha256 -out $D/$1.pem -extfile <(printf '%s\n' \
      "basicConstraints=CA:FALSE" \
      "keyUsage=critical,digitalSignature,keyEncipherment" \
      "extendedKeyUsage=serverAuth" \
      "subjectAltName=$3")
}
buat web  www.gresik.id      "DNS:www.gresik.id,DNS:www.int.gresik.id"
buat mail int-mail.gresik.id "DNS:int-mail.gresik.id"
buat vpn  fw.gresik.id       "DNS:fw.gresik.id"
chmod 600 $K/*.key

cp $D/ca.pem /usr/local/share/ca-certificates/gresik-root-ca.crt
update-ca-certificates
openssl verify -CAfile $D/ca.pem $D/web.pem $D/mail.pem $D/vpn.pem
