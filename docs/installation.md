# Installation and usage

[Back to README](../README.md)

## Requirements

The installer accepts only Linux Mint with `VERSION_ID=27` and requires a running systemd environment. Use a local desktop terminal, not an SSH session. You need sudo or root access, working configured APT repositories, an internet connection and a backup or VM snapshot.

Cinnamon, MATE and Xfce are intended targets; live and installed-system compatibility remain under validation.

## Download

The repository is public:

```bash
curl --fail --show-error --silent --location \
  https://raw.githubusercontent.com/Sumon-Kayal/mint27-oobe/main/setup.sh \
  -o setup.sh
```

For an authenticated download (for example, from a private fork), install GitHub CLI separately and authenticate with an account that has read access. Adjust the repository name when using a fork:

```bash
gh auth login
gh api --method GET -H 'Accept: application/vnd.github.raw+json' \
  repos/Sumon-Kayal/mint27-oobe/contents/setup.sh -f ref=main > setup.sh
```

Stop if the download fails. Review the file before executing it. Replace `main` with a reviewed commit SHA to pin the download. Do not pipe unreviewed remote code into a shell.

## Install

```bash
less setup.sh
bash setup.sh
```

The script prompts for confirmation and elevates privileges using sudo if needed. For an unattended run after review:

```bash
bash setup.sh --yes
```

APT or codec licensing prompts may still occur. The installer does not perform a full system upgrade.

## Verify

```bash
bash setup.sh --check
sudo ufw status verbose
```

The check verifies all eight packages, required executable availability and the configured firewall defaults. It does not validate hardware health, GUI functionality or multimedia playback.

## Post-installation

- Launch Firewall Configuration (GUFW), Users and Groups, Disks or GParted from the application menu where available.
- Run `rclone config` as your normal user to configure an optional cloud remote. No accounts or mounts are configured by the installer.
- Review SMART monitoring configuration and notifications for your hardware. The installer uses the package defaults.
- Review existing UFW rules and local services; an explicit rule may override the default policy.

## Rollback

Use the backup ID printed by the installer:

```bash
bash setup.sh --rollback backup-1234abcd
```

Rollback is interactive and restores firewall configuration only. See [safety and recovery](safety.md) before using it.
