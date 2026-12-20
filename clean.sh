#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
base_dir="$(pwd -P)"

if [ "$(id -u)" != "0" ]; then
	echo "Please run as root" >&2
	exit 1
fi

findmnt -rn -o TARGET | { grep "^${base_dir}/work/" || true; } | sort -r | xargs -r umount

losetup -n -O NAME,BACK-FILE | while read -r device file; do
	if [[ "$file" == "${base_dir}/work/"* ]]; then
		losetup -d "$device"
	fi
done

rm -rf --one-file-system work/* deploy/*
