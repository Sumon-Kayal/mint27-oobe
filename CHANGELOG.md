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
- Live Mint 27 VM validation pending.
