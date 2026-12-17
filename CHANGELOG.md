# Changelog

## 1.0.0-alpha.1

- Initial Bash installer, UFW desktop policy, GUFW, GNOME Users and Groups and official multimedia codecs.
- Firewall backup, rollback, verification and basic conflict detection.
- Mocked regression checks and GitHub Actions workflow.
- Add a dedicated ShellCheck CI job with explicit installation and all diagnostic levels enabled.
- Automatically discover shell scripts with a reusable local lint command.
- ShellCheck remains a development-only dependency; installer behavior is unchanged.
- Resolve the initial ShellCheck warnings and update checkout to the Node.js 24 runtime.
- Add archive preflight checks, a manual rollback recovery backup, and mocked EXIT handler tests.
- Document authenticated private-repository testing.
- Add experimental Mint 27 beta live-VM integration on ubuntu-latest with signed ISO verification, selectable desktops, QEMU acceleration detection and log artifacts.
- Print APT solver plans and permit only the native FFmpeg 62 to extra62 codec replacement, guarded again before dpkg execution; reject unrelated removals.
- Install GNOME Disks, Rclone, smartmontools and GParted by default; verify all eight packages and required commands, with a local Rclone transfer smoke test. No automatic partition operations or cloud account setup.
- Installed Mint 27 VM acceptance testing pending.
