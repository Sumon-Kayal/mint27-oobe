# Security policy

## Supported versions

The project is in alpha development. The current development branch is the only target for fixes; no stable release or guaranteed support period exists.

## Reporting a vulnerability

Use GitHub private vulnerability reporting if it is enabled for this repository. Otherwise contact the repository maintainer privately through an available GitHub contact channel. Do not post exploitable details, secrets or private system logs in a public issue.

Include the affected commit, Mint version and edition, reproduction steps, impact, and sanitized evidence. Do not run destructive tests against systems you do not own or administer.

## Security-sensitive areas

The installer runs privileged package and firewall commands. Review downloaded code, use a pinned reviewed revision, and test in a disposable VM. See [safety and recovery](docs/safety.md) for transaction safeguards, backup boundaries and known limitations.

GitHub Actions workflows are configured for CodeQL security scanning; standalone Bash is checked separately with ShellCheck and regression tests. CodeQL run #2 completed successfully after the repository became public. Private forks may require GitHub Code Security eligibility.

No response-time guarantee or security audit certification is claimed.
