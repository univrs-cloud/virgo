#!/bin/bash -e

install -v -m 644 files/fail2ban.local "/etc/fail2ban/"
install -v -m 644 files/jail.local "/etc/fail2ban/"

systemctl enable fail2ban
