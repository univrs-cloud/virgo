#!/bin/bash -e

install -v -d "/usr/share/virgo/sources.list.d"
install -v -m 0755 files/finish-install.sh "/usr/share/virgo/finish-install.sh"

# Snapshot the sources that built this image; live-build rewrites them after the hooks run.
if [ -f "/etc/apt/sources.list" ]; then
	install -v -m 644 "/etc/apt/sources.list" "/usr/share/virgo/sources.list"
fi
cp -a "/etc/apt/sources.list.d/." "/usr/share/virgo/sources.list.d/"

install -v -m 644 "/etc/hostname" "/etc/hosts" "/usr/share/virgo/"
