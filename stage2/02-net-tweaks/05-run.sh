#!/bin/bash -e

mkdir -p "${ROOTFS_DIR}/etc/sysctl.d"
install -v -m 644 files/90-nonlocal-bind.conf "${ROOTFS_DIR}/etc/sysctl.d/90-nonlocal-bind.conf"
install -v -m 644 files/90-disable-mptcp.conf "${ROOTFS_DIR}/etc/sysctl.d/90-disable-mptcp.conf"

mkdir -p "${ROOTFS_DIR}/etc/modprobe.d"
install -v -m 644 files/nf_conntrack.conf "${ROOTFS_DIR}/etc/modprobe.d/nf_conntrack.conf"
