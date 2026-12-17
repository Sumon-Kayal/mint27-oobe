# Mint 27 VM acceptance checklist

Pending on actual Cinnamon, MATE and Xfce installations. Take a VM snapshot first.

- [ ] Fresh installation with codecs absent: install all eight packages.
- [ ] Existing codecs: rerun without removing packages.
- [ ] Verify UFW defaults, logging, IPv6 rules and boot persistence after reboot.
- [ ] Verify outbound web/DNS, inbound denial from another VM, and an explicit allowed inbound rule.
- [ ] Verify GUFW and Users and Groups open and group membership can be managed on a disposable user.
- [ ] Play representative MP3, H.264/AAC media files.
- [ ] Launch GNOME Disks and GParted; verify drive information using a disposable disk only.
- [ ] Check SMART health on supported physical storage and review smartd configuration and notifications.
- [ ] Configure an optional Rclone test remote as a normal user and verify transfers; no credentials are required for CI.
- [ ] Verify pre-existing UFW rules survive setup and rollback.
- [ ] Test rollback from both active and inactive UFW with matching original startup state.
- [ ] Test failure recovery and inspect firewall after simulated failed verification.
- [ ] Test SSH rejection, conflicting services, wrong OS and unavailable package.
- [ ] Run twice and check the configuration, backups and package state.

## Mocked recovery tests

- Regression checks exercise successful and failed EXIT traps, preservation of exit codes, corrupt archive preflight and manual rollback fallback.
- These mocks do not prove actual UFW restoration on a live host.

## Static analysis

- Run `bash tests/lint.sh` after installing ShellCheck.
- CI fails on any ShellCheck diagnostic; the runner installs ShellCheck explicitly.
- Local ShellCheck execution remains unverified when the binary is unavailable.

## Automated Mint beta live VM

The integration workflow runs on `ubuntu-latest` and boots a signed official beta ISO in QEMU. Cinnamon is the default; MATE and Xfce can be selected manually. The test checks installation, UFW defaults, IPv6 configuration, actual IPv4 inbound allow/deny, outbound HTTPS, explicit rule preservation, repeated installation and interactive rollback. Serial logs and ISO verification logs are uploaded on completion. A live session cannot establish installed-system reboot persistence, GUI behavior, codec playback or real IPv6 traffic filtering; those remain in the manual checklist.

- APT safety regression: allow a no-removal plan or exact native codec replacement; reject unrelated removal, wrong architecture, missing replacement and unsupported hook protocol. The actual APT hook is tested with mock transaction records.

- Additional utility checks: verify all eight packages and required executables, print Rclone and smartctl versions, perform a temporary local Rclone copy and scan for SMART-capable devices without changing any disk. Physical SMART support, cloud authentication and GUI interaction remain manual checks.
