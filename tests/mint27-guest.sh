#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -Eeuo pipefail
export LC_ALL=C DEBIAN_FRONTEND=noninteractive
# Never execute this integration test on an installed or physical machine.
[[ -e /run/oobe-ci/setup.sh && -e /dev/ttyS0 && -d /run/systemd/system ]]
grep -qw boot=casper /proc/cmdline
systemd-detect-virt --quiet --vm
exec >/dev/ttyS0 2>&1
server_pid=''
finish() {
    local rc=$?
    trap - EXIT
    if [[ -n $server_pid ]]; then
        kill "$server_pid" 2>/dev/null || true
        wait "$server_pid" 2>/dev/null || true
    fi
    ip netns del oobe-test 2>/dev/null || true
    ip link del oobe-host 2>/dev/null || true
    if (( rc == 0 )); then
        printf '\nMINT27_OOBE_RESULT=PASS\n'
    else
        printf '\nMINT27_OOBE_RESULT=FAIL:%s\n' "$rc"
    fi
    exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
cat /etc/os-release
grep -qx 'ID=linuxmint' /etc/os-release
grep -Eq '^VERSION_ID="?27"?$' /etc/os-release
uname -a
free -h
df -h /
# NetworkManager may not yet be running when the kernel-command-line service starts.
systemctl start NetworkManager.service
nm-online -q -t 90
cd /run/oobe-ci
apt-cache policy libavcodec62 libavcodec-extra62 mint-meta-codecs || true
bash setup.sh --yes | tee /tmp/oobe-first.log
bash setup.sh --check
first=$(sed -n 's/^Firewall backup: \(backup-[[:alnum:]]\{8\}\)$/\1/p' /tmp/oobe-first.log)
[[ $first =~ ^backup-[[:alnum:]]{8}$ ]]
for pkg in ufw gufw gnome-system-tools mint-meta-codecs gnome-disk-utility rclone smartmontools gparted; do
    dpkg-query -W -f='${Package} ${Status}\n' "$pkg"
done
for executable in users-admin gufw gnome-disks rclone smartctl smartd gparted; do
    command -v "$executable"
done
rclone version
smartctl --version
# Check a local Rclone copy without accounts or network credentials.
mkdir -p /tmp/oobe-rclone/source /tmp/oobe-rclone/destination
printf 'mint27-oobe-rclone\n' > /tmp/oobe-rclone/source/sample.txt
rclone copy /tmp/oobe-rclone/source /tmp/oobe-rclone/destination
diff -u /tmp/oobe-rclone/source/sample.txt /tmp/oobe-rclone/destination/sample.txt
# A virtual disk may not expose physical SMART data; do not require it.
smartctl --scan
# Do not alter disks or launch destructive operations during CI.
echo 'Additional utility package and executable checks passed.'
# Test an actual IPv4 inbound TCP connection from an isolated network namespace.
ip netns add oobe-test
ip link add oobe-host type veth peer name oobe-peer
ip link set oobe-peer netns oobe-test
ip addr add 198.18.0.1/30 dev oobe-host
ip link set oobe-host up
ip -n oobe-test addr add 198.18.0.2/30 dev oobe-peer
ip -n oobe-test link set lo up
ip -n oobe-test link set oobe-peer up
mkdir -p /tmp/oobe-http
printf 'mint27-oobe-test\n' > /tmp/oobe-http/index.html
python3 -m http.server 18765 --bind 198.18.0.1 --directory /tmp/oobe-http &
server_pid=$!
probe() {
    ip netns exec oobe-test curl --noproxy '*' --fail --silent --show-error \
        --connect-timeout 3 --max-time 5 http://198.18.0.1:18765/
}
# Positive control: explicit rule makes the listener reachable.
ufw allow in on oobe-host to any port 18765 proto tcp
for _ in 1 2 3 4 5; do
    if grep -qx mint27-oobe-test <<< "$(probe)"; then break; fi
    sleep 1
done
grep -qx mint27-oobe-test <<< "$(probe)"
ufw --force delete allow in on oobe-host to any port 18765 proto tcp
if probe; then echo 'Unexpected inbound access without an allow rule' >&2; exit 1; fi
echo 'Inbound IPv4 default deny verified.'
# Verify outbound Internet access after enabling UFW.
curl --fail --silent --show-error --location --max-time 45 \
    https://linuxmint.com/ -o /dev/null
echo 'Outbound HTTPS verified.'
# Explicit rules must survive repeat installation and the second rollback.
ufw allow in on oobe-host to any port 18765 proto tcp
ufw status verbose > /tmp/oobe-before-second
bash setup.sh --yes | tee /tmp/oobe-second.log
bash setup.sh --check
second=$(sed -n 's/^Firewall backup: \(backup-[[:alnum:]]\{8\}\)$/\1/p' /tmp/oobe-second.log)
[[ $second =~ ^backup-[[:alnum:]]{8}$ && $first != "$second" ]]
grep -qx mint27-oobe-test <<< "$(probe)"
ufw status verbose > /tmp/oobe-after-second
diff -u /tmp/oobe-before-second /tmp/oobe-after-second
# script supplies the local interactive terminal required for rollback.
printf 'y\n' | script -q -e -c "bash /run/oobe-ci/setup.sh --rollback $second" /dev/null
bash setup.sh --check
grep -qx mint27-oobe-test <<< "$(probe)"
ufw --force delete allow in on oobe-host to any port 18765 proto tcp
printf 'y\n' | script -q -e -c "bash /run/oobe-ci/setup.sh --rollback $first" /dev/null
expected_runtime=$(cat "/var/lib/mint27-oobe/$first/runtime")
expected_boot=$(cat "/var/lib/mint27-oobe/$first/boot")
status=$(ufw status)
grep -qx "Status: $expected_runtime" <<< "$status"
actual_boot=$(systemctl is-enabled ufw.service || true)
[[ $actual_boot == "$expected_boot" ]]
echo 'Repeat installation and rollback verified.'
