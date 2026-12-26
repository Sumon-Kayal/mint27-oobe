# Changelog

All notable changes to this project are documented here. The format follows the grouping conventions of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and uses [Semantic Versioning](https://semver.org/).

## [1.0.0-alpha.1] — Unreleased

### Added

- Initial Bash installer for Linux Mint 27, including UFW, GUFW, GNOME Users and Groups and Mint Multimedia Codecs.
- GNOME Disks, Rclone, smartmontools and GParted as default packages.
- Desktop firewall defaults, IPv6 configuration, backup, verification and rollback.
- Common network-service conflict detection and concurrent-operation locking.
- APT simulation and a restricted native FFmpeg codec variant replacement guard.
- Regression tests, full ShellCheck linting and GitHub Actions workflows.
- CodeQL security scanning for GitHub Actions workflows on push, pull request and manual dispatch; Bash remains covered by ShellCheck and regression tests.
- Experimental signed Mint 27 beta QEMU integration on ubuntu-latest with selectable desktops, hardware acceleration detection and log artifacts.
- Local Rclone transfer and SMART utility checks in the guest.
- Authenticated private-repository installation instructions, contribution guidelines and security reporting guidance.

### Changed

- Use Node.js 24-compatible checkout and disable persistent checkout credentials.
- Consolidate all initial development under alpha.1.
- Organize user and developer documentation into dedicated guides and simplify the public README.
- Update documentation for public repository access and successful CodeQL execution.
- Record the maintainer-reported successful smoke test on one Linux Mint 27 host without overstating its coverage.

### Fixed

- Initial ShellCheck findings and rollback test false positives.
- Archive readability preflight and manual rollback recovery handling.
- Accept UFW's disabled-routed status while requiring the persisted DROP policy; add regression coverage for unsafe and missing policies.
- Hidden APT solver output; allow only the guarded codec replacement rather than unrestricted package removal.
- Automatic firewall rollback now runs when a command fails under `errexit`.
- ShellCheck SC2337 pipefail race in the live guest HTTP probes.

### Known limitations

- Only one maintainer-reported host smoke test is currently documented; the full installed-system acceptance matrix and a fresh passing VM integration run remain outstanding.
- Firewall rollback does not undo package changes.
- GUI interaction, codec playback, physical SMART data, cloud configuration, real IPv6 filtering and reboot persistence require additional validation.
