# Mint 27 OOBE

<p align="center">
  <a href="https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/regression.yml"><img src="https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/regression.yml/badge.svg?branch=main" alt="Regression checks"></a>
  <a href="https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/mint27-integration.yml"><img src="https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/mint27-integration.yml/badge.svg?branch=main" alt="Mint 27 VM integration"></a>
  <a href="https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/codeql.yml"><img src="https://github.com/Sumon-Kayal/mint27-oobe/actions/workflows/codeql.yml/badge.svg?branch=main" alt="CodeQL"></a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--only-blue.svg" alt="GPL-3.0-only"></a>
</p>

An unofficial post-installation utility for Linux Mint 27 (Adrien), designed to enable firewall protection and restore useful desktop administration tools.

## Features

- UFW firewall with GUFW, IPv6 support, backup and rollback.
- GNOME Users and Groups.
- Mint Multimedia Codecs.
- GNOME Disks and GParted.
- Rclone and SMART monitoring tools.

No custom repositories, telemetry or ISO modifications.

## Installation

Requires Linux Mint 27, a local desktop terminal, internet access and sudo privileges.

> [!WARNING]
> Alpha software (v1.0.0-alpha.1). A maintainer-reported successful run on one Linux Mint 27 system is recorded in the testing guide. This is an initial smoke test, not a completed compatibility matrix or production-readiness assessment. Back up your system and test in a disposable VM before wider use.

```bash
curl -fsSL https://raw.githubusercontent.com/Sumon-Kayal/mint27-oobe/main/setup.sh -o setup.sh && bash setup.sh
```

Run it as your normal user. The script checks the system, asks for your `sudo` password if needed, and asks for confirmation before making changes.

To review the script first, run the download part alone, then `less setup.sh` and `bash setup.sh`.

## Usage

```bash
bash setup.sh --check
bash setup.sh --help
```

See the [safety and recovery guide](docs/safety.md) for firewall rollback.

## Documentation

- [Installation and usage](docs/installation.md)
- [Configuration](docs/configuration.md)
- [Safety and recovery](docs/safety.md)
- [Testing](docs/testing.md)
- [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)

## License

[GPL-3.0-only](LICENSE). Not affiliated with the Linux Mint project.
