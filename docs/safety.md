# Safety and recovery

[Back to README](../README.md)

## Before running

Use a local console and take a snapshot or backup. This alpha installer modifies firewall policy and installs packages with administrative privileges. Review the script and existing network configuration first.

The script rejects detected SSH sessions and active common firewall/container/virtualization services: firewalld, nftables, netfilter-persistent, Docker, containerd, libvirtd, virtnetworkd and kubelet. These checks are not exhaustive. Custom rules, VPNs, manually started services and other remote sessions may not be detected.

## APT transaction safeguards

The installer updates package lists and simulates installation before making changes. It rejects unrelated package removals. A single native `libavcodec62` to `libavcodec-extra62` replacement is permitted only when the paired installation appears in the plan. For that path, an APT protocol 3 pre-install hook checks the actual transaction again before dpkg runs. The no-removal path uses APT's `--no-remove`.

The guarded codec replacement and package installation completed in the Cinnamon beta live integration runs #3 and #4; subsequent firewall verification failed. End-to-end validation remains pending. They do not provide a full package rollback or prevent every dependency upgrade. APT failures stop installation.

## Firewall backups

Backups are stored in root-only directories under:

```text
/var/lib/mint27-oobe/backup-XXXXXXXX/
```

Each completed backup contains an archive of `/etc/ufw` and `/etc/default/ufw`, runtime state, service enablement state and a completion marker. Backups are captured **after package installation and before OOBE firewall policy changes**. A lock prevents concurrent OOBE operations.

List available backups:

```bash
sudo ls -ld /var/lib/mint27-oobe/backup-*
```

## Recovery

If policy application or post-install verification fails, the installer attempts automatic firewall restoration and preserves the failure exit status. For manual recovery, select the desired backup ID:

```bash
bash setup.sh --rollback backup-1234abcd
```

Manual rollback captures a separate recovery backup before attempting the requested restoration. Restoration validates archive readability, may temporarily disable UFW, restores configuration and attempts to reinstate runtime and boot state.

> [!IMPORTANT]
> Rollback overwrites later UFW changes and does not uninstall packages, undo the codec replacement, restore arbitrary nftables rules or recover a complete OS snapshot.

If recovery fails, use a local console, inspect the reported backup and firewall status, and seek assistance before reconnecting an unprotected system.

## Known limitations

- Existing explicit firewall rules may override default deny policies.
- Deny routed traffic can affect forwarding, VMs, containers and sharing.
- Package availability, GUI compatibility and codec playback depend on the installed system.
- SMART results depend on physical hardware and controller support; cloud remotes require user configuration.
- The live VM test cannot establish installed-system reboot persistence.
- No claim of production readiness is made for alpha.1.
