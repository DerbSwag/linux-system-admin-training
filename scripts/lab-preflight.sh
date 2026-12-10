#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

export LC_ALL=C
failures=0
unverified_checks=0

report() {
    printf '[%s] %s\n' "$1" "$2"
    case "$1" in
        FAIL) failures=$((failures + 1)) ;;
    esac
}

unverified() {
    report NOT_VERIFIED "$1"
    unverified_checks=$((unverified_checks + 1))
}

available() {
    command -v "$1" >/dev/null 2>&1
}

if [[ $OSTYPE != linux* ]]; then
    report FAIL 'Unsupported platform. Run this in the Ubuntu training VM.'
    exit 2
fi

if [[ ! -r /etc/os-release ]]; then
    unverified 'Cannot read guest OS metadata.'
    exit 3
fi

os_id=''
os_version=''
while IFS='=' read -r key value; do
    case "$key" in
        ID) os_id=$value ;;
        VERSION_ID) os_version=$value ;;
    esac
done < /etc/os-release

if [[ -z $os_id || -z $os_version ]]; then
    unverified 'Guest distribution or version could not be read.'
    exit 3
fi

if [[ $os_id != ubuntu && $os_id != '"ubuntu"' ]] ||
   [[ $os_version != 24.04 && $os_version != '"24.04"' ]]; then
    report FAIL 'Unsupported guest OS. Ubuntu 24.04 LTS is required.'
    exit 2
fi

kernel_release=''
if [[ -r /proc/sys/kernel/osrelease ]]; then
    IFS= read -r kernel_release < /proc/sys/kernel/osrelease
fi
if [[ $kernel_release == *Microsoft* || $kernel_release == *microsoft* ]] ||
   { available systemd-detect-virt && systemd-detect-virt --container --quiet 2>/dev/null; }; then
    report FAIL 'Unsupported guest environment. Use the training VM console or SSH session.'
    exit 2
fi
report PASS 'Guest OS is Ubuntu 24.04 LTS.'

for utility in awk df free ip lsblk man nano nproc ssh systemctl systemd-detect-virt; do
    if available "$utility"; then
        report PASS "Required command available: $utility"
    else
        report FAIL "Required command missing: $utility"
    fi
done
if available vim || available vi; then
    report PASS 'Vim or vi is available.'
else
    report FAIL 'Required editor missing: Vim or vi.'
fi

if available nproc && cpu_count=$(nproc 2>/dev/null) && [[ $cpu_count =~ ^[0-9]+$ ]]; then
    if (( cpu_count >= 2 )); then
        report PASS "Available logical CPUs: $cpu_count (target: at least 2)."
    else
        report FAIL "Available logical CPUs: $cpu_count (target: at least 2)."
    fi
else
    unverified 'Available logical CPU count could not be measured.'
fi

if available free && available awk &&
   memory_output=$(free -m 2>/dev/null) &&
   memory=$(awk '/^Mem:/ {print $2, $7}' <<< "$memory_output") &&
   read -r total_ram available_ram <<< "$memory" &&
   [[ $total_ram =~ ^[0-9]+$ && $available_ram =~ ^[0-9]+$ ]]; then
    if (( total_ram >= 1800 )); then
        report PASS "Guest RAM: $total_ram MiB (guest minimum: 1800 MiB)."
    else
        report FAIL "Guest RAM: $total_ram MiB (guest minimum: 1800 MiB)."
    fi
    if (( available_ram < 256 )); then
        report WARN "Available RAM currently low: $available_ram MiB."
    else
        report PASS "Available RAM at sample time: $available_ram MiB."
    fi
else
    unverified 'Guest total and available RAM could not be measured.'
fi

if available lsblk && available awk &&
   disks=$(lsblk --bytes --nodeps --noheadings --output TYPE,SIZE 2>/dev/null); then
    disk_size=$(awk '$1 == "disk" {count++; size = $2} END {if (count == 1) print size}' <<< "$disks")
    if [[ $disk_size =~ ^[0-9]+$ ]]; then
        if (( disk_size >= 25000000000 )); then
            report PASS "Single guest disk capacity: $disk_size bytes (target: at least 25 GB)."
        else
            report FAIL "Single guest disk capacity: $disk_size bytes (target: at least 25 GB)."
        fi
    else
        unverified 'Guest disk capacity is ambiguous or unavailable. Confirm the assigned disk in Proxmox.'
    fi
else
    unverified 'Guest disk capacity could not be measured.'
fi

if available df && available awk &&
   filesystem=$(df -B1 --output=size,avail / 2>/dev/null) &&
   read -r root_capacity root_free <<< "$(awk 'NR == 2 {print $1, $2}' <<< "$filesystem")" &&
   [[ $root_capacity =~ ^[0-9]+$ && $root_free =~ ^[0-9]+$ ]]; then
    if (( root_free < 2000000000 )); then
        report WARN "Root filesystem capacity: $root_capacity bytes; low free space: $root_free bytes."
    else
        report PASS "Root filesystem capacity: $root_capacity bytes; free: $root_free bytes."
    fi
else
    unverified 'Root filesystem capacity and free space could not be measured.'
fi

init_name=''
if [[ -r /proc/1/comm ]]; then
    IFS= read -r init_name < /proc/1/comm
fi
if [[ -z $init_name ]]; then
    unverified 'PID 1 could not be inspected.'
    unverified 'SSH unit state could not be verified.'
elif [[ $init_name != systemd ]]; then
    report FAIL 'systemd is not the guest init process.'
    unverified 'SSH unit state could not be verified.'
elif available systemctl && systemctl show --property=Version --value >/dev/null 2>&1; then
    report PASS 'systemd is PID 1 and its manager responds.'
    ssh_active=0
    ssh_inspected=0
    for unit in ssh.service ssh.socket; do
        if properties=$(systemctl show --property=LoadState --property=ActiveState "$unit" 2>/dev/null); then
            load_state=''
            active_state=''
            while IFS='=' read -r key value; do
                case "$key" in
                    LoadState) load_state=$value ;;
                    ActiveState) active_state=$value ;;
                esac
            done <<< "$properties"
            if [[ -n $load_state && -n $active_state ]]; then
                ssh_inspected=$((ssh_inspected + 1))
            fi
            if [[ $load_state == loaded && $active_state == active ]]; then
                ssh_active=1
                report PASS "OpenSSH unit active: $unit"
            fi
        fi
    done
    if (( ssh_active == 0 )); then
        if (( ssh_inspected == 2 )); then
            report FAIL 'Neither ssh.service nor ssh.socket is active and loaded.'
        else
            unverified 'Could not determine whether OpenSSH is available from its units.'
        fi
    fi
else
    unverified 'systemd manager could not be queried.'
    unverified 'SSH unit state could not be verified.'
fi

if available ip && available awk &&
   links=$(ip -o link show 2>/dev/null) &&
   link_counts=$(awk -F '[<>]' '
        NF < 3 {invalid = 1}
        NF >= 3 && $2 !~ /(^|,)LOOPBACK(,|$)/ {
            total++
            if ($2 ~ /(^|,)UP(,|$)/) up++
        }
        END {
            if (invalid || NR == 0) exit 1
            print total + 0, up + 0
        }
    ' <<< "$links") &&
   [[ $link_counts =~ ^[0-9]+[[:space:]][0-9]+$ ]] &&
   read -r interface_count up_count <<< "$link_counts" &&
   (( up_count <= interface_count )); then
    if (( up_count > 0 )); then
        report PASS "Non-loopback interfaces: $interface_count; administratively up: $up_count."
    else
        report WARN "Non-loopback interfaces: $interface_count; none administratively up."
    fi
else
    unverified 'Local interface command or parser failed; interface counts could not be verified.'
fi

report NOT_VERIFIED 'Confirm Proxmox allocation and snapshot recovery in the training lab.'
report NOT_VERIFIED 'Confirm network isolation, controlled egress and SSH from Windows separately.'

if (( failures > 0 )); then
    exit 1
fi
if (( unverified_checks > 0 )); then
    exit 3
fi
exit 0
