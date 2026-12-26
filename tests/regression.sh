#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -Eeuo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=setup.sh
source ./setup.sh
# Keep the complete default package and executable contracts covered.
[[ "${PACKAGES[*]}" == 'ufw gufw gnome-system-tools mint-meta-codecs gnome-disk-utility rclone smartmontools gparted' ]]
[[ "${REQUIRED_COMMANDS[*]}" == 'ufw gufw users-admin gnome-disks rclone smartctl smartd gparted' ]]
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
( unset SSH_CONNECTION SSH_CLIENT SSH_TTY; ! remote_session || exit 1; SSH_CLIENT='test'; remote_session )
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
    printf 'active\n' > "$scratch/backup/runtime"
    : > "$trace"
    tar() { return 1; }
    ! restore "$scratch/backup" || exit 1
    [[ ! -s $trace ]]
)
# Exercise the EXIT handler with success, failure and failed recovery.
(
    # Invoked indirectly by the EXIT trap through rollback_on_exit.
    # shellcheck disable=SC2317,SC2329
    restore() { printf '%s\n' "$1" >> "$scratch/recovery-trace"; }
    trap 'rollback_on_exit "$?" "$scratch/backup"' EXIT
    exit 0
)
[[ ! -e $scratch/recovery-trace ]]
rc=0
(
    # Invoked indirectly by the EXIT trap through rollback_on_exit.
    # shellcheck disable=SC2317,SC2329
    restore() { printf '%s\n' "$1" >> "$scratch/recovery-trace"; }
    trap 'rollback_on_exit "$?" "$scratch/backup"' EXIT
    exit 42
) || rc=$?
[[ $rc == 42 ]]
grep -Fxq "$scratch/backup" "$scratch/recovery-trace"
rc=0
(
    # Invoked indirectly by the EXIT trap through rollback_on_exit.
    # shellcheck disable=SC2317,SC2329
    restore() { return 1; }
    trap 'rollback_on_exit "$?" "$scratch/backup"' EXIT
    exit 43
) 2> "$scratch/recovery-error" || rc=$?
[[ $rc == 43 ]]
grep -q 'Automatic rollback failed' "$scratch/recovery-error"
# Failed manual rollback attempts the separately captured recovery backup.
(
    mkdir -p "$scratch/target"
    touch "$scratch/target/complete" "$scratch/target/ufw.tar"
    backup() { printf '%s\n' "$scratch/recovery"; }
    restore() { printf '%s\n' "$1" >> "$scratch/manual-trace"; [[ $1 == "$scratch/recovery" ]]; }
    ! manual_rollback "$scratch/target" || exit 1
    printf '%s\n' "$scratch/target" "$scratch/recovery" > "$scratch/manual-expected"
    diff -u "$scratch/manual-expected" "$scratch/manual-trace"
)
# UFW can display disabled routing even when the configured policy is DROP.
printf 'DEFAULT_FORWARD_POLICY="DROP"\n' > "$scratch/forward"
verify_routed_policy 'Default: deny (incoming), allow (outgoing), deny (routed)' "$scratch/forward"
verify_routed_policy 'Default: deny (incoming), allow (outgoing), disabled (routed)' "$scratch/forward"
for invalid in 'Default: deny (incoming), allow (outgoing), allow (routed)' 'Default: allow (incoming), allow (outgoing), disabled (routed)' 'Default: deny (incoming), deny (outgoing), disabled (routed)'; do
    if verify_routed_policy "$invalid" "$scratch/forward"; then exit 1; fi
done
for invalid in ACCEPT REJECT; do
    printf 'DEFAULT_FORWARD_POLICY="%s"\n' "$invalid" > "$scratch/forward"
    if verify_routed_policy 'Default: deny (incoming), allow (outgoing), disabled (routed)' "$scratch/forward"; then exit 1; fi
done
printf 'DEFAULT_FORWARD_POLICY="DROP"\nDEFAULT_FORWARD_POLICY="ACCEPT"\n' > "$scratch/forward"
if verify_routed_policy 'Default: deny (incoming), allow (outgoing), disabled (routed)' "$scratch/forward"; then exit 1; fi
: > "$scratch/forward"
if verify_routed_policy 'Default: deny (incoming), allow (outgoing), disabled (routed)' "$scratch/forward"; then exit 1; fi
# APT dry-run policy: no removals, exact codec swap, and blocked alternatives.
apt_plan_allowed amd64 <<'PLAN'
Inst ufw (1.0 Ubuntu)
PLAN
apt_plan_allowed amd64 <<'PLAN'
Remv libavcodec62 [1.0]
Inst libavcodec-extra62 (1.0 Ubuntu)
PLAN
if apt_plan_allowed amd64 <<'PLAN'
Remv libavcodec62 [1.0]
PLAN
then exit 1; fi
if apt_plan_allowed amd64 <<'PLAN'
Remv libavcodec62 [1.0]
Remv cinnamon [1.0]
Inst libavcodec-extra62 (1.0 Ubuntu)
PLAN
then exit 1; fi
if apt_plan_allowed amd64 <<'PLAN'
Remv libavcodec62:i386 [1.0]
Inst libavcodec-extra62 (1.0 Ubuntu)
PLAN
then exit 1; fi
# Check the actual transaction hook independently of APT or dpkg.
write_apt_guard "$scratch/guard" amd64
"$scratch/guard" <<'PLAN'
VERSION 3
APT::Example=1

libavcodec62 1 amd64 same > - - none **REMOVE**
libavcodec-extra62 - - none < 1 amd64 same /tmp/extra.deb
PLAN
if "$scratch/guard" <<'PLAN'
VERSION 3

libavcodec62 1 amd64 same > - - none **REMOVE**
libavcodec-extra62 - - none < 1 amd64 same /tmp/extra.deb
cinnamon 1 amd64 none > - - none **REMOVE**
PLAN
then exit 1; fi
if "$scratch/guard" <<'PLAN'
VERSION 2

libavcodec62 1 > - **REMOVE**
PLAN
then exit 1; fi
printf 'Regression checks passed.\n'
# A command failing under errexit must still restore the firewall.
cat > "$scratch/errexit.sh" <<'CASE'
source ./setup.sh
STATE=$1
# Skip the root and systemd gates; every system operation is mocked.
eval "$(declare -f main | sed 's/EUID != 0/0 != 0/; s|-d /run/systemd/system|-d /|')"
supported_os() { :; }
remote_session() { return 1; }
conflicts() { :; }
install_packages() { :; }
backup() { printf '%s\n' "$STATE/backup-test"; }
restore() { printf 'RESTORED %s\n' "$1"; }
apply_policy() { false; }
main --yes
CASE
rc=0
out=$(bash "$scratch/errexit.sh" "$scratch/state" 2>&1) || rc=$?
[[ $rc == 1 ]]
grep -qx "RESTORED $scratch/state/backup-test" <<< "$out"
