# Mint 27 OOBE — Community Edition

A small, unofficial post-installation setup utility for Linux Mint 27 (Adrien), targeting Cinnamon, MATE and Xfce. No ISO modifications, telemetry, custom repositories or background OOBE service.

**Status:** 1.0.0-alpha.1. Test in a disposable Mint 27 VM first. Not affiliated with Linux Mint. Live installation, firewall and GUI compatibility have not yet been validated.

## Features

- UFW with default deny incoming, allow outgoing and deny routed traffic, low logging, IPv6 enabled and startup enabled.
- GUFW graphical firewall management.
- GNOME Users and Groups (`gnome-system-tools`, command `users-admin`).
- Official Mint Multimedia Codecs (`mint-meta-codecs`).
- GNOME Disks (`gnome-disk-utility`) for drive management, imaging and SMART information where supported.
- Rclone (`rclone`) for local and cloud file transfers. No account, remote or mount is automatically configured; use `rclone config` as your normal user.
- SMART tools (`smartmontools`, `smartctl`, `smartd`) using distribution package defaults. Hardware support and monitoring/notification settings vary.
- GParted (`gparted`) for advanced partition management. Installation does not repartition or format any disk.
- APT dependencies only, no PPAs added or system-wide upgrades requested. APT may replace the standard FFmpeg libavcodec62 with the matching libavcodec-extra62 codec variant; unrelated package removals are refused by both the simulated and actual transaction guards.
- Firewall configuration backup, verification and rollback. Existing explicit UFW rules are retained and may override defaults.

## Installation

From a local Mint 27 desktop, download the script, inspect it, then execute it. The following URL is for public access; while this repository is private use the authenticated download below.

```sh
curl --fail --show-error --silent --location https://raw.githubusercontent.com/Sumon-Kayal/mint27-oobe/main/setup.sh -o setup.sh
less setup.sh
bash setup.sh
```

For private repository testing, authenticate GitHub CLI on the Mint machine and download without putting a token into a URL or command history:

```sh
gh auth login
gh api -H 'Accept: application/vnd.github.raw+json' repos/Sumon-Kayal/mint27-oobe/contents/setup.sh -f ref=main --method GET > setup.sh
less setup.sh
bash setup.sh
```

For reproducible installations, replace `main` in the URL with a reviewed commit SHA. Do not pipe unreviewed remote scripts directly into a root shell.

For unattended use after reviewing the script: `bash setup.sh --yes`.

## Verification and rollback

```sh
bash setup.sh --check
sudo ufw status verbose
```

The installer prints a backup ID such as `backup-1234abcd`. To restore the firewall:

```sh
bash setup.sh --rollback backup-1234abcd
```

Backups are root-only in `/var/lib/mint27-oobe/`. They capture the UFW files and service/runtime state **after package installation, before firewall changes**. Rollback restores those files and settings; it does not uninstall packages, revert APT changes, restore arbitrary nftables rules or preserve later UFW changes. It may briefly disable UFW during restoration. Manual rollback first captures a separate recovery backup and attempts to restore it if the requested rollback fails. If automatic recovery fails, use local console access and inspect the backup. A full system snapshot is recommended before testing.

## Safety and limitations

Use locally, not over SSH. The installer checks for common running firewall/container/virtualization services and refuses if detected. This is not exhaustive: custom nftables rules, manually started services, VPNs, virtual networking and remote sessions without SSH environment variables may not be detected. Review these manually. Existing explicit UFW rules may allow incoming connections; the installer intentionally does not erase them. The default routed policy can affect forwarding. The codec library replacement is not undone by firewall rollback. Package installation may require codec licensing confirmation; APT failures stop installation. Codec availability and hardware playback depend on the system. No user or group membership is modified. Re-running is supported and creates a new backup. No automatic full OS rollback is provided.

## Testing

```sh
bash -n setup.sh
bash tests/regression.sh
sudo apt install shellcheck
bash tests/lint.sh
```

CI checks syntax, mocked helper behavior and all ShellCheck diagnostic levels (errors, warnings, info and style). The separate ShellCheck job runs on pushes, pull requests and manual dispatch, and fails on any diagnostic; ShellCheck is a development dependency only. CI does not enable a firewall on the runner. See `TESTING.md` for the manual VM acceptance checklist.

## Mint 27 beta VM integration

Run **Mint 27 beta VM integration** from the Actions tab (select a branch and Cinnamon, MATE or Xfce). A push modifying the installer, integration workflow or its harness also starts a Cinnamon smoke test. The host uses `ubuntu-latest`, QEMU/KVM when available or TCG otherwise, and the official beta live ISO verified against the signed Mint checksum manifest. No firewall changes are applied to the host. Logs are retained as an artifact for three days.

The guest runs the installer, verifies all eight packages, executable availability, local Rclone file transfer and SMART tool availability, checks firewall state, probes real IPv4 inbound filtering and outbound HTTPS, repeats setup, and exercises rollback. It must emit an explicit success marker. This is a disposable live session, not a disk installation: GUI interaction, actual multimedia playback, physical SMART health reporting, configured cloud remotes, IPv6 packet filtering and reboot persistence still require installed-VM acceptance tests. Beta repositories and live boot can change; a green run is not assumed until verified. Private-repository runner minutes apply.

## License

GPL-3.0-only. Dependencies retain their own licenses.

## References

- [Mint multimedia codecs](https://linuxmint-installation-guide.readthedocs.io/en/latest/codecs.html)
- [Ubuntu firewall documentation](https://ubuntu.com/server/docs/how-to/security/firewalls/)
- [Ubuntu 26.04 GNOME System Tools package](https://packages.ubuntu.com/resolute/gnome-system-tools)
