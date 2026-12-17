#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -Eeuo pipefail
export LC_ALL=C
VERSION=1.0.0-alpha.1
PACKAGES=(ufw gufw gnome-system-tools mint-meta-codecs)
STATE=/var/lib/mint27-oobe
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
usage() { printf '%s\n' 'Mint 27 OOBE' 'Usage: bash setup.sh [--yes | --check | --rollback BACKUP_ID | --help | --version]' 'Run locally. --yes accepts the desktop firewall policy and package installation.'; }
supported_os() (
    # shellcheck disable=SC1090
    source "$1"
    [[ ${ID:-} == linuxmint && ${VERSION_ID:-} == 27 ]]
)
remote_session() { [[ -n ${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-} ]]; }
conflicts() {
    local svc
    for svc in firewalld nftables netfilter-persistent docker containerd libvirtd virtnetworkd kubelet; do
        if systemctl is-active --quiet "$svc.service"; then
            printf 'Conflicting or network-sensitive service: %s\n' "$svc" >&2
            return 1
        fi
    done
}
set_ipv6() {
    local file=$1
    if grep -Eq '^[[:space:]]*IPV6=' "$file"; then
        sed -i -E 's/^[[:space:]]*IPV6=.*/IPV6=yes/' "$file"
    else
        printf '\nIPV6=yes\n' >> "$file"
    fi
}
apply_policy() {
    set_ipv6 /etc/default/ufw
    ufw default deny incoming
    ufw default allow outgoing
    ufw default deny routed
    ufw logging low
    ufw --force enable
    ufw reload
    systemctl enable ufw.service
}
verify() {
    local p status
    for p in "${PACKAGES[@]}"; do
        [[ $(dpkg-query -W -f='${Status}' "$p" 2>/dev/null) == 'install ok installed' ]] || return 1
    done
    command -v users-admin >/dev/null || return 1
    status=$(ufw status verbose) || return 1
    printf '%s\n' "$status"
    grep -qx 'Status: active' <<< "$status" || return 1
    grep -Eq '^Default: deny \(incoming\), allow \(outgoing\), deny \(routed\)' <<< "$status" || return 1
    grep -Eq '^Logging: on \(low\)' <<< "$status" || return 1
    grep -qx 'IPV6=yes' /etc/default/ufw || return 1
    systemctl is-enabled --quiet ufw.service || return 1
}
backup() {
    local dir status boot
    dir=$(mktemp -d "$STATE/backup-XXXXXXXX") || return 1
    status=$(ufw status) || return 1
    case "$status" in
        'Status: active'*) printf 'active\n' > "$dir/runtime" ;;
        'Status: inactive'*) printf 'inactive\n' > "$dir/runtime" ;;
        *) return 1 ;;
    esac
    boot=$(systemctl is-enabled ufw.service 2>/dev/null) || true
    case "$boot" in enabled|disabled) ;; *) printf 'Unsupported UFW service state: %s\n' "$boot" >&2; return 1;; esac
    printf '%s\n' "$boot" > "$dir/boot"
    tar -C / -cpf "$dir/ufw.tar" etc/ufw etc/default/ufw || return 1
    touch "$dir/complete" || return 1
    printf '%s\n' "$dir"
}
restore() {
    local dir=$1 runtime boot
    [[ -f $dir/complete && -f $dir/ufw.tar ]] || return 1
    runtime=$(cat "$dir/runtime") || return 1
    boot=$(cat "$dir/boot") || return 1
    [[ $runtime == active || $runtime == inactive ]] || return 1
    [[ $boot == enabled || $boot == disabled ]] || return 1
    # Reject unreadable archives before disrupting the running firewall.
    tar -tf "$dir/ufw.tar" >/dev/null || return 1
    ufw --force disable || return 1
    tar -C / -xpf "$dir/ufw.tar" || return 1
    if [[ $runtime == active ]]; then
        ufw --force enable || return 1
        ufw reload || return 1
    else
        ufw --force disable || return 1
    fi
    systemctl "${boot%d}" ufw.service || return 1
}
rollback_on_exit() {
    local rc=$1 dir=$2
    trap - EXIT INT TERM
    if (( rc != 0 )); then
        printf "Setup failed; restoring firewall.\n" >&2
        restore "$dir" || printf "Automatic rollback failed; use --rollback %s locally.\n" "${dir##*/}" >&2
    fi
    exit "$rc"
}
manual_rollback() {
    local target=$1 recovery
    [[ -f $target/complete && -f $target/ufw.tar ]] || return 1
    recovery=$(backup) || return 1
    printf "Pre-rollback recovery backup: %s\n" "${recovery##*/}"
    if restore "$target"; then
        return 0
    fi
    printf "Rollback failed; restoring pre-rollback state.\n" >&2
    restore "$recovery" || printf "Recovery failed; retry --rollback %s locally.\n" "${recovery##*/}" >&2
    return 1
}
confirm() {
    local answer
    [[ -t 0 ]] || fail 'Interactive terminal required; use --yes for unattended installation.'
    printf '%s [y/N] ' "$1"
    read -r answer
    [[ $answer == y || $answer == Y || $answer == yes ]] || fail 'Cancelled.'
}
main() {
    local mode=${1:-} dir='' id=''
    case "$mode" in
        --help|-h) usage; return;;
        --version) printf '%s\n' "$VERSION"; return;;
        ''|--yes|--check) [[ $# -le 1 ]] || fail 'Unexpected arguments.';;
        --rollback) [[ $# -eq 2 && $2 =~ ^backup-[a-zA-Z0-9]{8}$ ]] || fail 'Specify a valid backup ID.'; id=$2;;
        *) usage; fail 'Unknown option.';;
    esac
    supported_os /etc/os-release || fail 'Linux Mint 27 required.'
    remote_session && fail 'Run from the local desktop, not SSH.'
    [[ -d /run/systemd/system ]] || fail 'A running systemd desktop is required.'
    if (( EUID != 0 )); then
        sudo -- bash "$(realpath -- "${BASH_SOURCE[0]}")" "$@"
        return
    fi
    if [[ $mode == --check ]]; then verify || fail 'Configuration verification failed.'; return; fi
    conflicts || fail 'Review existing network services before proceeding.'
    umask 077
    install -d -m 0700 "$STATE"
    exec 9>"$STATE/lock"
    flock -n 9 || fail 'Another OOBE operation is running.'
    if [[ $mode == --rollback ]]; then
        confirm "Restore $id? Changes made to UFW since that backup will be overwritten."
        manual_rollback "$STATE/$id" || fail 'Rollback failed. Inspect UFW locally.'
        printf 'Firewall restored. Packages retained.\n'
        return
    fi
    printf '%s\n' 'Installing UFW, GUFW, GNOME Users and Groups, Mint codecs.' 'Existing UFW rules are retained. New inbound and routed traffic is denied by default.' 'Local services, file sharing, VMs or custom firewall rules may require manual review.'
    if [[ $mode != --yes ]]; then confirm 'Continue?'; fi
    apt-get -o APT::Update::Error-Mode=any update
    apt-get -s --no-remove install "${PACKAGES[@]}" >/dev/null
    apt-get -y --no-remove install "${PACKAGES[@]}"
    conflicts || fail 'Network service conflict detected after package installation.'
    dir=$(backup) || fail 'Could not back up firewall; policy unchanged by OOBE.'
    printf 'Firewall backup: %s\n' "${dir##*/}"
    # Roll back the policy if a later command or verification fails.
    trap 'rollback_on_exit "$?" "$dir"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    apply_policy
    verify || fail 'Post-install verification failed.'
    trap - EXIT INT TERM
    printf 'Mint 27 OOBE completed. No reboot normally required.\n'
}
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
