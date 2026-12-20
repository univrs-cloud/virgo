#!/bin/bash -e

install -v -m 640 -o root -g nut files/nut.conf files/ups.conf files/upsd.conf files/upsd.users files/upsmon.conf "/etc/nut/"

install -v -d "/etc/systemd/system/nut-driver@.service.d"
install -v -m 644 files/retry.conf "/etc/systemd/system/nut-driver@.service.d/"

install -v -m 644 files/63-virgo-nut-hotplug.rules "/etc/udev/rules.d/"
