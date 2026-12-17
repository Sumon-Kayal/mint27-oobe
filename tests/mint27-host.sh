#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -Eeuo pipefail
export LC_ALL=C
cd "$(dirname "${BASH_SOURCE[0]}")/.."
desktop=${1:-cinnamon}
case "$desktop" in cinnamon|mate|xfce) ;; *) echo 'Invalid desktop' >&2; exit 2;; esac
logs=${2:-"$PWD/mint27-logs"}
mkdir -p "$logs"
logs=$(realpath "$logs")
work=$(mktemp -d)
vm_pid=''
cleanup() {
    if [[ -n $vm_pid ]]; then
        kill "$vm_pid" 2>/dev/null || true
        wait "$vm_pid" 2>/dev/null || true
    fi
    if mountpoint -q "$work/iso-mount"; then
        sudo umount "$work/iso-mount" || return 1
    fi
    rm -rf -- "$work"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
base=https://pub.linuxmint.io/testing
iso="linuxmint-27-$desktop-64bit-beta.iso"
fingerprint=27DEB15644C6B3CF3BD7D291300F846BA25BAE09
export GNUPGHOME="$work/gnupg"
mkdir -m 700 "$GNUPGHOME"
download() {
    curl --fail --show-error --silent --location --retry 3 --retry-all-errors \
        --connect-timeout 20 --max-time 900 "$base/$1" -o "$work/$1"
}
download sha256sum.txt
download sha256sum.txt.gpg
gpg --batch --keyserver hkps://keyserver.ubuntu.com --recv-keys "$fingerprint" ||
    gpg --batch --keyserver hkps://keys.openpgp.org --recv-keys "$fingerprint"
gpg --batch --status-fd 1 --verify "$work/sha256sum.txt.gpg" "$work/sha256sum.txt" > "$logs/signature.log"
awk -v key="$fingerprint" '$2=="VALIDSIG" && ($3==key || $NF==key) {ok=1} END {exit !ok}' "$logs/signature.log"
download "$iso"
awk -v name="$iso" '$2==name || $2=="*"name {print; n++} END {if(n!=1) exit 1}' \
    "$work/sha256sum.txt" > "$work/selected.sha256"
(cd "$work" && sha256sum --strict -c selected.sha256) | tee "$logs/checksum.log"
mkdir "$work/iso-mount"
sudo mount -o loop,ro "$work/$iso" "$work/iso-mount"
shopt -s nullglob
kernels=("$work/iso-mount"/casper/vmlinuz*)
initrds=("$work/iso-mount"/casper/initrd*)
if (( ${#kernels[@]} != 1 || ${#initrds[@]} != 1 )); then
    ls -la "$work/iso-mount/casper" >&2
    echo 'Unexpected live ISO kernel/initrd layout' >&2
    exit 1
fi
cp "${kernels[0]}" "$work/vmlinuz"
cp "${initrds[0]}" "$work/initrd"
sudo umount "$work/iso-mount"
mkdir "$work/payload"
cp setup.sh "$work/payload/setup.sh"
cp tests/mint27-guest.sh "$work/payload/guest.sh"
xorriso -as mkisofs -quiet -R -J -V OOBECI -o "$work/payload.iso" "$work/payload"
# Use KVM when it is exposed and functional; otherwise emulate in software.
accel=(-accel 'tcg,thread=multi' -cpu max)
if [[ -c /dev/kvm ]]; then
    sudo chown "$(id -u):$(id -g)" /dev/kvm || true
    probe_rc=0
    timeout 3s qemu-system-x86_64 -accel kvm -cpu host -m 256 \
        -nodefaults -display none -monitor none -serial none -S \
        > "$logs/kvm-probe.log" 2>&1 || probe_rc=$?
    if [[ $probe_rc == 124 ]]; then
        accel=(-accel kvm -cpu host)
    fi
fi
printf 'QEMU acceleration: %s\n' "${accel[*]}" | tee "$logs/acceleration.log"
# The guest executes only a read-only copy of the checked-out scripts.
# The ISO is not modified; the VM has no host directory mounts or credentials.
cmdline='boot=casper live-media=/dev/sr0 console=ttyS0,115200n8 noprompt noeject'
cmdline+=' systemd.run="/bin/mkdir -p /run/oobe-ci"'
cmdline+=' systemd.run="/bin/mount -o ro LABEL=OOBECI /run/oobe-ci"'
cmdline+=' systemd.run="/bin/bash /run/oobe-ci/guest.sh"'
cmdline+=' systemd.run_success_action=poweroff systemd.run_failure_action=poweroff'
touch "$logs/serial.log"
qemu-system-x86_64 "${accel[@]}" -m 5120 -smp 2 -display none -monitor none \
    -no-reboot -serial "file:$logs/serial.log" \
    -kernel "$work/vmlinuz" -initrd "$work/initrd" -append "$cmdline" \
    -drive "file=$work/$iso,media=cdrom,readonly=on,format=raw" \
    -drive "file=$work/payload.iso,if=virtio,readonly=on,format=raw" \
    -nic user,model=e1000 > "$logs/qemu.log" 2>&1 &
vm_pid=$!
# A successful QEMU process exit alone is not a successful test.
# Stop on the explicit guest result (or a bounded timeout).
deadline=$((SECONDS + 50 * 60))
while kill -0 "$vm_pid" 2>/dev/null && (( SECONDS < deadline )); do
    if grep -aEq '^MINT27_OOBE_RESULT=(PASS|FAIL:[0-9]+)[[:space:]]?$' "$logs/serial.log"; then
        break
    fi
    sleep 5
done
tail -n 240 "$logs/serial.log" || true
# Retain package solver lines even when shutdown messages fill the tail.
grep -aE '^(Remv |Purg |Inst |E:|Error:|OOBE refused|MINT27_OOBE_RESULT=)' "$logs/serial.log" || true
grep -aEq '^MINT27_OOBE_RESULT=PASS[[:space:]]?$' "$logs/serial.log" ||
    { echo 'Mint integration failed or timed out: inspect serial and QEMU logs.' >&2; exit 1; }
echo 'Mint 27 live VM integration passed.'
