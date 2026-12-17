# Mint 27 VM acceptance checklist

Pending on actual Cinnamon, MATE and Xfce installations. Take a VM snapshot first.

- [ ] Fresh installation with codecs absent: install all four packages.
- [ ] Existing codecs: rerun without removing packages.
- [ ] Verify UFW defaults, logging, IPv6 rules and boot persistence after reboot.
- [ ] Verify outbound web/DNS, inbound denial from another VM, and an explicit allowed inbound rule.
- [ ] Verify GUFW and Users and Groups open and group membership can be managed on a disposable user.
- [ ] Play representative MP3, H.264/AAC media files.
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
