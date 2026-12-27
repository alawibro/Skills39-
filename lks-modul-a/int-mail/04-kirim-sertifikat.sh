#!/bin/bash
# Syarat: fw, web-lb, web01, web02 sudah punya openssh-server.
# Password user "user": Skills39!
set -e
D=/opt/grading/ca; K=$D/private
scp $D/ca.pem $D/vpn.pem $K/vpn.key user@10.20.30.1:/tmp/
scp $D/ca.pem $D/web.pem $K/web.key user@172.16.10.100:/tmp/
scp $D/ca.pem user@172.16.10.200:/tmp/
scp $D/ca.pem user@172.16.10.254:/tmp/
