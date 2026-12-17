#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if ! command -v shellcheck >/dev/null 2>&1; then
    printf '%s\n' 'ShellCheck is required. Install it with: sudo apt install shellcheck' >&2
    exit 1
fi
# Scan every shell script, excluding Git internals; preserve spaces in paths.
find . -type d -name .git -prune -o -type f -name '*.sh' -print0 |
    xargs -0 -r shellcheck --external-sources --severity=style --
