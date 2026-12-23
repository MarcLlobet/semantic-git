#!/usr/bin/env bash
# What the GitHub Action runs. On a pull request it checks its commits and its
# title, which squash merges use as the commit message. Elsewhere, the commits
# that `git semantic check` checks by default.
# Environment, set by action.yml: BASE_REF, HEAD_SHA, PR_TITLE, and
# SEMANTIC_GIT_AUTHOR (read by check-message).
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
semantic="$root/bin/git-semantic"

# "[skip]" anywhere in the pull request title turns the whole check off
shopt -s nocasematch
if [[ ${PR_TITLE:-} == *"[skip]"* ]]; then
  echo "[skip] in the pull request title: nothing to check"
  exit 0
fi
shopt -u nocasematch

# actions/checkout fetches one commit. Fetch the pull request's own commits, and
# the tip of its base, so that the workflow needs no fetch-depth.
fetch_pull_request() {
  [ "$(git rev-parse --is-shallow-repository)" = true ] || return 0
  git fetch -q --no-tags --depth=1 origin "+refs/heads/${BASE_REF}:refs/remotes/origin/${BASE_REF}"
  git fetch -q --no-tags --shallow-exclude="refs/heads/${BASE_REF}" origin "$HEAD_SHA" ||
    git fetch -q --no-tags --unshallow origin
}

status=0
if [ -n "${BASE_REF:-}" ]; then
  fetch_pull_request
  "$semantic" check "origin/${BASE_REF}..${HEAD_SHA:-HEAD}" || status=1
else
  "$semantic" check || status=1
fi

if [ -n "${PR_TITLE:-}" ]; then
  file="$(mktemp)"
  printf '%s\n' "$PR_TITLE" >"$file"
  "$semantic" check-message "$file" || status=1
  rm -f "$file"
fi

# The release the pull request calls for, as the "release" output and in the
# job summary. The title counts too: a squash merge uses it as the message.
if [ -n "${BASE_REF:-}" ]; then
  # shellcheck source=../lib/semantic-git.sh
  . "$root/lib/semantic-git.sh"
  # shellcheck source=../lib/semantic-check.sh
  . "$root/lib/semantic-check.sh"
  # shellcheck source=../lib/semantic-release.sh
  . "$root/lib/semantic-release.sh"
  release="$(semantic_release_level "origin/${BASE_REF}..${HEAD_SHA:-HEAD}" "${PR_TITLE:-}")"
  echo "release: $release"
  [ -z "${GITHUB_OUTPUT:-}" ] || echo "release=$release" >>"$GITHUB_OUTPUT"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    case "$release" in
      none) echo "This pull request calls for **no release**." ;;
      *) echo "This pull request calls for a **$release** release." ;;
    esac >>"$GITHUB_STEP_SUMMARY"
  fi
fi

exit "$status"
