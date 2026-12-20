#!/bin/bash -e

echo "${TIMEZONE_DEFAULT}" > "/etc/timezone"
rm -f "/etc/localtime"

dpkg-reconfigure -f noninteractive tzdata
