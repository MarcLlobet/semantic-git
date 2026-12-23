#!/usr/bin/env bash
# Installs the release tools that the end-to-end tests run (tests/tools/*.bats),
# each in its own folder, the way a user's project would have it.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
for dir in "$root"/tests/tools/*/; do
  echo "Installing ${dir#"$root"/}"
  (cd "$dir" && npm ci --no-audit --no-fund --loglevel=error)
done
