#!/usr/bin/env bash
# Adds the latest successful docs preview of every open pull request to
# <site-dir>/PR-<number>/. Only branches of this repository (never forks).
# Needs the gh CLI and GH_TOKEN. Used by .github/workflows/pages.yml.
set -euo pipefail

site="${1:?usage: add-previews.sh <site-dir>}"
workflow="${PREVIEW_WORKFLOW:-docs-preview.yml}"

prs="$(gh pr list --state open --limit 100 --json number,headRefName,isCrossRepository \
  --jq '.[] | select(.isCrossRepository | not) | "\(.number) \(.headRefName)"')"

while read -r number branch; do
  [ -n "$number" ] || continue
  run_id="$(gh run list --workflow "$workflow" --branch "$branch" --status success \
    --limit 1 --json databaseId --jq '.[0].databaseId // empty')"
  if [ -z "$run_id" ]; then
    echo "PR #$number: no preview build yet, skipping"
    continue
  fi
  if gh run download "$run_id" --name site-preview --dir "$site/PR-$number"; then
    echo "PR #$number: preview added (run $run_id)"
  else
    echo "PR #$number: preview expired or missing, skipping"
  fi
done <<<"$prs"
