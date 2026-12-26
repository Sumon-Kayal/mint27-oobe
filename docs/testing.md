# Testing

[Back to README](../README.md)

## Local checks

Run from the repository root on a development system:

```bash
sudo apt install shellcheck
bash -n setup.sh
bash -n tests/regression.sh
bash -n tests/lint.sh
bash -n tests/mint27-host.sh
bash -n tests/mint27-guest.sh
bash tests/regression.sh
bash tests/lint.sh
```

The regression suite uses mocks and temporary files; it does not install packages or enable the host firewall. It covers OS and package contracts, IPv6 configuration editing, network-service detection, policy command ordering, routed-status and persisted DROP verification, archive preflight, rollback and EXIT handling, and allowed/rejected APT transaction records.

ShellCheck scans all shell scripts at style severity, including errors, warnings and informational findings. Only narrowly scoped documented suppressions are used. ShellCheck is a development dependency, not an installer dependency.

## GitHub Actions

| Workflow | Host | Triggers |
| --- | --- | --- |
| [Regression checks](../.github/workflows/regression.yml) | ubuntu-24.04 | Push, pull request, manual |
| [CodeQL](../.github/workflows/codeql.yml) | ubuntu-latest | Push, pull request, manual |
| [Mint 27 beta VM integration](../.github/workflows/mint27-integration.yml) | ubuntu-latest | Manual, selected main-branch installer/harness changes |

CodeQL uses the Actions language extractor and security-extended queries to scan GitHub Actions workflow security on every push and pull request (all branches) and manual dispatch. It does not analyze standalone Bash source; ShellCheck and regression tests remain the Bash checks. Code scanning requires an eligible repository and GitHub Code Security where applicable; private forks may require GitHub Code Security eligibility. The public repository completed CodeQL run #2 successfully. A manually dispatched workflow uses the selected ref.

To run the integration workflow manually, open **Actions → Mint 27 beta VM integration → Run workflow**, choose a branch and select Cinnamon, MATE or Xfce. Cinnamon is the default for automatic runs.

The host downloads the official beta ISO and signed checksum manifest, verifies the pinned Mint signing-key fingerprint and image SHA-256, boots QEMU using KVM when available or TCG otherwise, and supplies a read-only script payload. The guest has 5 GiB RAM and two vCPUs. The workflow timeout is 90 minutes, with a 50-minute guest result deadline. Host, signature, checksum, QEMU and serial logs are uploaded when available and retained for three days. Public standard-hosted runner usage follows GitHub's public repository policy; private forks may incur runner-minute charges.

### Live guest coverage

- Mint 27 boot and OS identification.
- Actual APT installation and verification of all eight packages and required commands.
- Local Rclone copy and comparison, SMART utility version and device scan.
- UFW policy and IPv6 configuration verification.
- Actual IPv4 inbound deny and explicit allow-rule probes; outbound HTTPS.
- Repeat installation, explicit rule preservation and interactive rollback.

A run succeeds only after the guest emits `MINT27_OOBE_RESULT=PASS`. A booted VM or passing lint job alone is not an integration pass. See the [Actions tab](https://github.com/Sumon-Kayal/mint27-oobe/actions) for current results.

## Integration and host smoke-test status

A maintainer reported on 26 December 2026 that the installer is working on a Linux Mint 27 system. This is recorded as one successful host smoke test; the exact desktop edition, test steps, command output and reboot/persistence results were not captured in the report. Do not interpret it as validation across Cinnamon, MATE and Xfce or as proof of every feature.

Cinnamon live runs [#3](https://github.com/Sumon-Kayal/mint27-oobe/actions/runs/50116349226) and [#4](https://github.com/Sumon-Kayal/mint27-oobe/actions/runs/50118876430) reached firewall verification after successful package installation and the guarded codec replacement. Both failed because UFW displayed `disabled (routed)` rather than `deny (routed)`. The verifier now accepts either display with a separately checked persisted DROP policy. A fresh passing run is still required.

## Installed-system acceptance checklist

Run separately on Cinnamon, MATE and Xfce in disposable installed VMs. Take a snapshot first.

- [ ] Install all eight packages from a fresh system with codecs absent.
- [ ] Repeat with codecs already present; reject unrelated removals.
- [ ] Verify UFW defaults, logging, IPv4 and IPv6 traffic behavior and persistence after reboot.
- [ ] Verify outbound web/DNS, inbound denial from another VM and an explicit inbound allow rule.
- [ ] Launch GUFW and Users and Groups; manage a disposable user's group membership.
- [ ] Play representative MP3 and H.264/AAC media.
- [ ] Launch GNOME Disks and GParted; inspect a disposable disk.
- [ ] Check physical SMART health on supported storage and review smartd notifications.
- [ ] Configure an optional Rclone test remote as a normal user and verify transfers.
- [ ] Verify explicit rules survive setup and rollback.
- [ ] Test rollback for active and inactive UFW with original startup state.
- [ ] Simulate failed verification and inspect recovery.
- [ ] Test SSH rejection, conflicting services, unsupported OS and unavailable packages.
- [ ] Run twice and inspect configuration, backups and installed packages.

The live guest cannot establish GUI behavior, actual codec playback, physical SMART data, cloud authentication, real IPv6 filtering or reboot persistence on installed systems.
