# Default configuration

[Back to README](../README.md)

## Packages

All packages are requested through APT using the system's configured repositories. Already installed packages are handled by APT. The installer does not remove alternative Mint applications intentionally.

| Package | Purpose | Verified executable |
| --- | --- | --- |
| `ufw` | Firewall | `ufw` |
| `gufw` | Graphical firewall management | `gufw` |
| `gnome-system-tools` | Users and Groups | `users-admin` |
| `mint-meta-codecs` | Mint multimedia codec metapackage | Package status only |
| `gnome-disk-utility` | GNOME Disks | `gnome-disks` |
| `rclone` | Local and cloud file transfers | `rclone` |
| `smartmontools` | SMART disk monitoring tools | `smartctl`, `smartd` |
| `gparted` | Partition management | `gparted` |

## Firewall policy

| Setting | Default |
| --- | --- |
| Incoming | Deny |
| Outgoing | Allow |
| Routed traffic | Deny |
| Logging | Low |
| IPv6 | Enabled in UFW configuration |
| Runtime | Active |
| UFW systemd unit | Enabled |
| Existing explicit rules | Retained |

UFW may display `disabled (routed)` when kernel forwarding is off. Verification accepts that status only when the saved default forwarding policy is `DROP`; it does not enable kernel forwarding. The default policy applies to traffic not covered by more specific rules. The installer does not reset UFW rules or guarantee that every inbound connection is blocked.

## Other settings

- No automatic user/group membership changes.
- No partition creation, resizing or formatting.
- No Rclone account, remote, mount or credential configuration.
- SMART utilities use distribution package defaults; service behavior and hardware support are not guaranteed by the installer.
- No new package repository, OOBE daemon or telemetry.

## References

- [Linux Mint multimedia codecs](https://linuxmint-installation-guide.readthedocs.io/en/latest/codecs.html)
- [Ubuntu firewall documentation](https://ubuntu.com/server/docs/how-to/security/firewalls/)
- [Ubuntu package search](https://packages.ubuntu.com/)
- [Rclone documentation](https://rclone.org/docs/)
- [GParted documentation](https://gparted.org/documentation.php)
- [smartmontools](https://www.smartmontools.org/)
