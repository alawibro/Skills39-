#!/bin/bash
cat /etc/resolv.conf > /run/resolv.conf.sebelum-vpn
{
  echo "search gresik.id"
  env | sed -n 's/^foreign_option_[0-9]*=dhcp-option DNS /nameserver /p'
} > /etc/resolv.conf
