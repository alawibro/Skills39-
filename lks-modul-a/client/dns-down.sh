#!/bin/bash
[ -f /run/resolv.conf.sebelum-vpn ] && cat /run/resolv.conf.sebelum-vpn > /etc/resolv.conf
