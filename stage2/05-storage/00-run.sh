#!/bin/bash -e

install -v -d "/usr/lib/x86_64-linux-gnu/udisks2/modules"
install -v -m 600 files/empty "/usr/lib/x86_64-linux-gnu/udisks2/modules/"

install -v -m 644 files/zfs.conf "/etc/modprobe.d/"

install -v -m 644 files/smb.conf "/etc/samba/"

install -v -d "/etc/sanoid"
install -v -m 644 files/sanoid.conf "/etc/sanoid/"

if [ -n "${FIRST_USER_PASS}" ]; then
  echo -e "${FIRST_USER_PASS}\n${FIRST_USER_PASS}" | smbpasswd -a -s "${FIRST_USER_NAME}"
fi
