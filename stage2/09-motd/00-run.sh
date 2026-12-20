#!/bin/bash -e

install -v -m 755 files/01-custom "/etc/update-motd.d/"

> /etc/motd
rm -f /etc/update-motd.d/10-uname
