#!/bin/bash -e

mkdir -p "/etc/sysctl.d"
install -v -m 644 files/90-nonlocal-bind.conf "/etc/sysctl.d/90-nonlocal-bind.conf"
install -v -m 644 files/90-disable-mptcp.conf "/etc/sysctl.d/90-disable-mptcp.conf"

mkdir -p "/etc/modprobe.d"
install -v -m 644 files/nf_conntrack.conf "/etc/modprobe.d/nf_conntrack.conf"
