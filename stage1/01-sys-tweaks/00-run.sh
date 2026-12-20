#!/bin/bash -e
if ! id "$FIRST_USER_NAME" > /dev/null 2>&1; then
	adduser --disabled-login --comment "" "$FIRST_USER_NAME"
fi
if [ -n "$FIRST_USER_PASS" ]; then
	chpasswd <<< "$FIRST_USER_NAME:$FIRST_USER_PASS"
	usermod -s /bin/bash "$FIRST_USER_NAME"
fi
