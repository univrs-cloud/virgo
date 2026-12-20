#!/bin/bash -e

mkdir -p "/etc/NetworkManager/dispatcher.d/pre-up.d"
install -v -m 755 files/wait-for-gateway "/etc/NetworkManager/dispatcher.d/pre-up.d/10-wait-for-gateway"
install -v -m 755 files/reannounce-mdns "/etc/NetworkManager/dispatcher.d/50-reannounce-mdns"
