#!/usr/bin/env bash
# What the GitHub Action runs. Checks the commits of a pull request and its title.
# Environment, set by action.yml: RANGE, COMMITS, TITLE, BASE_REF, PR_TITLE, and
# SEMANTIC_GIT_AUTHOR (read by check-message).
set -euo pipefail

semantic="$(cd "$(dirname "$0")/.." && pwd)/bin/git-semantic"

# "[skip]" anywhere in the pull request title turns the whole check off
shopt -s nocasematch
if [[ "${PR_TITLE:-} ${TITLE:-}" == *"[skip]"* ]]; then
  echo "[skip] in the pull request title: nothing to check"
  exit 0
fi
shopt -u nocasematch

status=0

if [ "${COMMITS:-true}" = "true" ]; then
  range="${RANGE:-}"
  if [ -z "$range" ] && [ -n "${BASE_REF:-}" ]; then
    range="origin/${BASE_REF}..HEAD"
  fi
  "$semantic" check "$range" || status=1
fi

if [ -n "${TITLE:-}" ]; then
  file="$(mktemp)"
  printf '%s\n' "$TITLE" >"$file"
  "$semantic" check-message "$file" || status=1
  rm -f "$file"
fi

exit "$status"
