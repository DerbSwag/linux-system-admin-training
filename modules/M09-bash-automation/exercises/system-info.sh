#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
export LC_ALL=C

for tool in date nproc free awk; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf '[NOT_VERIFIED] required_tool=%s\n' "$tool"
        exit 3
    fi
done
if ! sample_time=$(date -u '+%Y-%m-%dT%H:%M:%SZ'); then
    printf '[NOT_VERIFIED] timestamp unavailable\n'
    exit 3
fi
if ! cpu_count=$(nproc) || [[ ! $cpu_count =~ ^[0-9]+$ ]]; then
    printf '[NOT_VERIFIED] CPU count unavailable\n'
    exit 3
fi
if ! memory_output=$(free -m); then
    printf '[NOT_VERIFIED] memory query failed\n'
    exit 3
fi
if ! memory=$(awk '/^Mem:/ {print $2, $7}' <<< "$memory_output") ||
   ! read -r total available <<< "$memory" ||
   [[ ! $total =~ ^[0-9]+$ || ! $available =~ ^[0-9]+$ ]]; then
    printf '[NOT_VERIFIED] memory output could not be parsed\n'
    exit 3
fi
printf '%s [PASS] cpu_count=%s memory_total_mib=%s memory_available_mib=%s\n' \
    "$sample_time" "$cpu_count" "$total" "$available"
