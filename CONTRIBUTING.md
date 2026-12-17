# Contributing

Thank you for helping improve Mint 27 OOBE.

## Scope

Keep changes focused on safe post-installation setup using existing distribution packages. Avoid custom repositories, unnecessary background services and destructive system operations.

## Development workflow

1. Create a topic branch from main.
2. Make a focused change and update the corresponding documentation.
3. Add regression tests for behavior changes, especially privileged operations.
4. Run the local syntax, regression and ShellCheck tests described in [docs/testing.md](docs/testing.md).
5. Open a pull request describing the change, risks and validation results.

For changes affecting actual package installation or firewall behavior, include Mint VM integration evidence when available. Never test destructive changes on a production machine.

## Coding guidelines

- Use Bash and preserve strict error handling.
- Quote expansions and validate external input.
- Keep privileged operations explicit and avoid hiding errors.
- Preserve existing firewall rules and unrelated packages.
- Do not broaden APT removal exceptions without documented justification and tests.
- Keep regression tests isolated from host firewall and package state.
- Document any narrowly scoped ShellCheck suppression.

## Reporting issues

Include Mint edition/version, repository commit, relevant command, expected and actual behavior, and sanitized logs. Do not share credentials, tokens, private paths or cloud configuration. For vulnerabilities, see [SECURITY.md](SECURITY.md).

Contributions to project source are licensed under [GPL-3.0-only](LICENSE).
