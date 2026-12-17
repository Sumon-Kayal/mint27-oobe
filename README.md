# Mint 27 OOBE

[![Regression checks](https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/regression.yml/badge.svg?branch=main)](https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/regression.yml)
[![Mint 27 beta VM integration](https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/mint27-integration.yml/badge.svg?branch=main)](https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/mint27-integration.yml)
[![CodeQL](https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/codeql.yml/badge.svg?branch=main)](https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/codeql.yml)
[![License: GPL-3.0-only](https://img.shields.io/badge/license-GPL--3.0--only-blue.svg)](LICENSE)

An unofficial, community-maintained post-installation setup utility for Linux Mint 27 (Adrien). It enables a desktop firewall policy and installs useful administration, multimedia, storage and cloud-transfer tools from the configured APT repositories.

> [!WARNING]
> **Development status: v1.0.0-alpha.1.** Test in a disposable virtual machine first. Cinnamon, MATE and Xfce are intended targets; end-to-end installation and installed-system compatibility are not yet established.

## Features

- UFW desktop firewall policy, IPv6 configuration, low logging and boot enablement.
- Graphical firewall, user/group, disk and partition management.
- Official Mint multimedia codecs, Rclone and SMART utilities.
- Firewall configuration backup, verification and rollback.
- APT transaction safeguards and common network-service conflict detection.
- No custom repositories, telemetry, ISO modifications or OOBE daemon.

## Requirements

- Linux Mint 27 with a running systemd desktop.
- Local terminal access and root or sudo privileges.
- Internet access and working configured APT repositories.
- A system snapshot or suitable backup before testing.

## Quick start

### Public repository

The following command works only after the repository is made public:

```bash
curl -fsSL https://raw.githubusercontent.com/Sumon-Kayal/mint27-oobe/main/setup.sh -o setup.sh
```

Review the downloaded script before running it:

```bash
less setup.sh
bash setup.sh
```

### Private repository

While the repository is private, authenticate GitHub CLI with an account that has repository access:

```bash
gh auth login
gh api --method GET -H 'Accept: application/vnd.github.raw+json' \
  repos/Sumon-Kayal/mint27-oobe/contents/setup.sh -f ref=main > setup.sh
```

Only execute the downloaded file after the download succeeds and you have reviewed it. For reproducibility, use a reviewed commit SHA rather than the moving main branch.

## Usage

| Command | Purpose |
| --- | --- |
| `bash setup.sh` | Interactive installation |
| `bash setup.sh --yes` | Accept installation without the interactive confirmation |
| `bash setup.sh --check` | Verify package, executable and firewall configuration |
| `bash setup.sh --rollback BACKUP_ID` | Restore a previous firewall backup interactively |
| `bash setup.sh --help` | Show usage |
| `bash setup.sh --version` | Show version |

## Documentation

| Document | Description |
| --- | --- |
| [Installation and usage](docs/installation.md) | Download, requirements, options and post-installation steps |
| [Configuration](docs/configuration.md) | Default packages and firewall policy |
| [Safety and recovery](docs/safety.md) | APT safeguards, rollback and limitations |
| [Testing](docs/testing.md) | Local tests, CI and VM acceptance checklist |
| [Contributing](CONTRIBUTING.md) | Development and contribution workflow |
| [Security policy](SECURITY.md) | Reporting vulnerabilities |
| [Changelog](CHANGELOG.md) | Version history |

## Development

```bash
bash tests/regression.sh
bash tests/lint.sh
```

Install ShellCheck on the development system before running the lint command. See [testing](docs/testing.md) for the full test procedure.

## License

[GPL-3.0-only](LICENSE). Installed packages retain their respective licenses.

## Acknowledgements

This project uses software maintained by Linux Mint, Ubuntu and the upstream package developers. It is not affiliated with or endorsed by the Linux Mint project.
