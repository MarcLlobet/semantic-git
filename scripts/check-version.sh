#!/usr/bin/env bash
# Verifies that every place that carries the version agrees.
# Usage: scripts/check-version.sh [vX.Y.Z]   (tag to compare against, optional)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

pkg="$(sed -n 's/.*"version": "\(.*\)".*/\1/p' package.json | head -n 1)"
lib="$(sed -n 's/^SEMANTIC_GIT_VERSION="\(.*\)"/\1/p' lib/semantic-git.sh)"
formula="$(sed -n 's|.*/archive/refs/tags/v\([0-9.]*\)\.tar\.gz.*|\1|p' packaging/homebrew/semantic-git.rb)"
tag="${1:-}"
tag="${tag#v}"

echo "package.json: $pkg"
echo "lib:          $lib"
echo "formula:      $formula"
[ -n "$tag" ] && echo "tag:          $tag"

fail=0
[ "$pkg" = "$lib" ] || fail=1
[ "$pkg" = "$formula" ] || fail=1
[ -z "$tag" ] || [ "$pkg" = "$tag" ] || fail=1

if [ "$fail" -ne 0 ]; then
  echo "Version mismatch" >&2
  exit 1
fi
echo "Versions are consistent."
