#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
export LC_ALL=C

if (( $# != 3 )); then
    printf 'Usage: bash health-check.sh SERVICE ABSOLUTE_DIRECTORY WARN_PERCENT\n' >&2
    exit 64
fi
service=$1
disk_path=$2
warn_percent=$3
if [[ ! $service =~ ^[a-zA-Z0-9][a-zA-Z0-9_.@-]*\.service$ ]] ||
   (( ${#service} > 128 )) ||
   [[ $disk_path != /* ]] || ! test -d "$disk_path" ||
   [[ ! $warn_percent =~ ^([1-9]|[1-9][0-9]|100)$ ]]; then
    printf '[FAIL] invalid arguments; use a training service, existing directory and threshold 1-100\n' >&2
    exit 64
fi
for tool in date systemctl df awk; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf '[NOT_VERIFIED] required_tool=%s\n' "$tool"
        exit 3
    fi
done
if ! sample_time=$(date -u '+%Y-%m-%dT%H:%M:%SZ'); then
    printf '[NOT_VERIFIED] timestamp unavailable\n'
    exit 3
fi

failed=0
warned=0
unknown=0
record() {
    printf '%s [%s] %s\n' "$sample_time" "$1" "$2"
    case "$1" in
        FAIL) failed=1 ;;
        WARN) warned=1 ;;
        NOT_VERIFIED) unknown=1 ;;
    esac
}

if properties=$(systemctl show --property=LoadState --property=ActiveState -- "$service" 2>/dev/null); then
    load_state=''
    active_state=''
    while IFS='=' read -r key value; do
        case "$key" in
            LoadState) load_state=$value ;;
            ActiveState) active_state=$value ;;
        esac
    done <<< "$properties"
    if [[ $load_state == not-found ]]; then
        record FAIL 'service_state=not-found'
    elif [[ $load_state != loaded ]]; then
        record NOT_VERIFIED 'service_load_state could not be confirmed'
    else
        case "$active_state" in
            active) record PASS 'service_state=active' ;;
            inactive|failed) record FAIL "service_state=$active_state" ;;
            activating|deactivating|reloading) record WARN "service_state=$active_state" ;;
            *) record NOT_VERIFIED 'service_active_state could not be interpreted' ;;
        esac
    fi
else
    record NOT_VERIFIED 'service query failed'
fi

if disk_output=$(df --output=pcent -- "$disk_path" 2>/dev/null) &&
   used_percent=$(awk 'NR == 2 && $0 ~ /^[[:space:]]*[0-9]+%[[:space:]]*$/ {gsub(/[[:space:]%]/, ""); print; valid = 1} END {if (NR != 2 || !valid) exit 1}' <<< "$disk_output") &&
   [[ $used_percent =~ ^(0|[1-9][0-9]?|100)$ ]]; then
    if (( used_percent >= warn_percent )); then
        record WARN "disk_used_percent=$used_percent threshold=$warn_percent"
    else
        record PASS "disk_used_percent=$used_percent threshold=$warn_percent"
    fi
else
    record NOT_VERIFIED 'disk command or output validation failed'
fi

if (( failed )); then
    exit 2
fi
if (( unknown )); then
    exit 3
fi
if (( warned )); then
    exit 1
fi
exit 0
