#!/bin/bash -e

mkdir -p "/etc/iptables"
install -v -m 644 files/rules.v4 "/etc/iptables/rules.v4"
install -v -m 644 files/rules.v6 "/etc/iptables/rules.v6"

systemctl enable netfilter-persistent
