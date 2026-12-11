#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
if test -e /var/lib/linux-training-M05/fail-request; then
    printf 'synthetic failure requested; exit=42\n' >&2
    exit 42
fi
printf 'synthetic service started\n'
while :; do
    sleep 15
    printf 'synthetic heartbeat\n'
done
