#!/bin/bash -e

rm -f "/etc/ssh/"ssh_host_*
rm -f "/var/lib/dbus/machine-id"
: > "/etc/machine-id"
ln -sfn /etc/machine-id "/var/lib/dbus/machine-id"

rm -f "/var/lib/systemd/random-seed"
rm -f "/root/.bash_history"

find "/var/log" -type f -exec truncate -s 0 {} +
