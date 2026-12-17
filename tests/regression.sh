#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -Eeuo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=setup.sh
source ./setup.sh
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
printf 'ID=linuxmint\nVERSION_ID=27\n' > "$scratch/os"
supported_os "$scratch/os"
printf 'ID=linuxmint\nVERSION_ID=22.3\n' > "$scratch/os"
! supported_os "$scratch/os" || exit 1
printf 'ID=ubuntu\nVERSION_ID=27\n' > "$scratch/os"
! supported_os "$scratch/os" || exit 1
printf 'IPV6=no\nOTHER=value\n' > "$scratch/ufw"
set_ipv6 "$scratch/ufw"
grep -qx IPV6=yes "$scratch/ufw"
grep -qx OTHER=value "$scratch/ufw"
set_ipv6 "$scratch/ufw"
[[ $(grep -c '^IPV6=' "$scratch/ufw") == 1 ]]
printf 'OTHER=value\n' > "$scratch/ufw"
set_ipv6 "$scratch/ufw"
grep -qx IPV6=yes "$scratch/ufw"
( unset SSH_CONNECTION SSH_CLIENT SSH_TTY; ! remote_session || exit 1; SSH_CLIENT=test; remote_session )
# Mock systemctl; no system firewall or package changes occur.
systemctl() { [[ $* == 'is-active --quiet docker.service' ]]; }
! conflicts || exit 1
systemctl() { return 1; }
conflicts
[[ $(bash setup.sh --version) == 1.0.0-alpha.1 ]]
bash setup.sh --help >/dev/null
if bash setup.sh --unknown >/dev/null 2>&1; then exit 1; fi
# Validate policy and recovery command ordering without touching /etc.
(
    trace="$scratch/trace"
    set_ipv6() { printf 'ipv6 %s\n' "$*" >> "$trace"; }
    ufw() { printf 'ufw %s\n' "$*" >> "$trace"; }
    systemctl() { printf 'systemctl %s\n' "$*" >> "$trace"; }
    tar() { printf 'tar %s\n' "$*" >> "$trace"; }
    apply_policy
    cat > "$scratch/expected" <<'EXPECTED'
ipv6 /etc/default/ufw
ufw default deny incoming
ufw default allow outgoing
ufw default deny routed
ufw logging low
ufw --force enable
ufw reload
systemctl enable ufw.service
EXPECTED
    diff -u "$scratch/expected" "$trace"
    mkdir "$scratch/backup"
    touch "$scratch/backup/complete" "$scratch/backup/ufw.tar"
    printf 'active\n' > "$scratch/backup/runtime"
    printf 'enabled\n' > "$scratch/backup/boot"
    : > "$trace"
    restore "$scratch/backup"
    grep -qx 'ufw --force disable' "$trace"
    grep -qx 'ufw --force enable' "$trace"
    grep -qx 'systemctl enable ufw.service' "$trace"
    printf 'inactive\n' > "$scratch/backup/runtime"
    printf 'disabled\n' > "$scratch/backup/boot"
    : > "$trace"
    restore "$scratch/backup"
    grep -qx 'systemctl disable ufw.service' "$trace"
    ! grep -qx 'ufw --force enable' "$trace" || exit 1
    printf 'invalid\n' > "$scratch/backup/runtime"
    ! restore "$scratch/backup" || exit 1
)
printf 'Regression checks passed.\n' 
