#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
base_dir="$(pwd -P)"

if [ "$(id -u)" != "0" ]; then
    echo "Please run as root" >&2
    exit 1
fi

findmnt -rn -o TARGET | { grep "^${base_dir}/work/" || true; } | sort -r | xargs -r umount

rm -rf --one-file-system work/* deploy/*
