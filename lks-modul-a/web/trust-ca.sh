#!/bin/bash
# Jalankan di web-lb, web01, web02 setelah int-mail/04-kirim-sertifikat.sh
set -e
cp /tmp/ca.pem /usr/local/share/ca-certificates/gresik-root-ca.crt
update-ca-certificates
