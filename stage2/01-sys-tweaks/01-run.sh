#!/bin/bash -e
user_home="/home/$FIRST_USER_NAME"

usermod --pass='*' root

groupadd -f -r input
usermod -aG adm,dialout,cdrom,audio,users,sudo,video,games,plugdev,input,netdev,render "$FIRST_USER_NAME"

if [ "$PASSWORDLESS_SUDO" = "1" ]; then
	printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$FIRST_USER_NAME" > /etc/sudoers.d/010-virgo
	chmod 0440 /etc/sudoers.d/010-virgo
	visudo -cf /etc/sudoers.d/010-virgo
fi

if [ -n "$PUBKEY_SSH_FIRST_USER" ]; then
	install -d -m 700 -o "$FIRST_USER_NAME" -g "$FIRST_USER_NAME" "$user_home/.ssh"
	printf '%s\n' "$PUBKEY_SSH_FIRST_USER" > "$user_home/.ssh/authorized_keys"
	chown "$FIRST_USER_NAME:$FIRST_USER_NAME" "$user_home/.ssh/authorized_keys"
	chmod 600 "$user_home/.ssh/authorized_keys"
fi

install -d /etc/ssh/sshd_config.d
printf 'PermitRootLogin no\nMaxStartups 30:30:100\n' > /etc/ssh/sshd_config.d/10-virgo.conf
if [ "$PUBKEY_ONLY_SSH" = "1" ]; then
	printf 'PubkeyAuthentication yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\n' >> /etc/ssh/sshd_config.d/10-virgo.conf
fi
install -m 644 -D files/ssh-regenerate-host-keys.conf /etc/systemd/system/ssh.service.d/10-host-keys.conf
if [ "$ENABLE_SSH" = "1" ]; then
	systemctl enable ssh
else
	systemctl disable ssh
fi

setupcon --force --save-only -v
sed -i -e 's/^FONTFACE=.*/FONTFACE=""/' -e 's/^FONTSIZE=.*/FONTSIZE=""/' /etc/default/console-setup
sed -i 's/PLACEHOLDER//' /etc/default/keyboard
dpkg-reconfigure keyboard-configuration console-setup

if [ -e /etc/avahi/avahi-daemon.conf ]; then
	sed -i -e 's/^#\?use-ipv6=.*/use-ipv6=no/' -e 's/^#\?publish-workstation=.*/publish-workstation=yes/' /etc/avahi/avahi-daemon.conf
fi
install -m 755 -D files/avahi-allow-interfaces /usr/local/sbin/avahi-allow-interfaces
install -m 644 -D files/avahi-allow-interfaces.service /lib/systemd/system/avahi-allow-interfaces.service
systemctl enable avahi-allow-interfaces
