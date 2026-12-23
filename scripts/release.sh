#!/usr/bin/env bash
# Releases semantic-git, from .github/workflows/release.yml on every push to main.
#
# semantic-release decides from the commits since the latest vX.Y.Z tag whether
# there's a release and which one, with semantic-git's own types (.releaserc.js).
# If there is, it tags, writes the GitHub Release and publishes to npm. Then the
# major tag (v1) moves to it, for "uses: MarcLlobet/semantic-git@v1".
#
# It runs the semantic-release of tests/tools/semantic-release: the same version
# that the end-to-end tests run.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

# Trusted publishing needs npm 11.5.1 or later.
npm install --global --no-audit --no-fund --loglevel=error npm@latest
(cd tests/tools/semantic-release && npm ci --no-audit --no-fund --loglevel=error)

tests/tools/semantic-release/node_modules/.bin/semantic-release "$@"

tag="$(git tag --points-at HEAD --list 'v[0-9]*.[0-9]*.[0-9]*' | sort -V | tail -n 1)"
if [ -n "$tag" ] && [[ " $* " != *" --dry-run "* ]]; then
  major="${tag%%.*}"
  git tag -f "$major" "$tag"
  git push -f origin "refs/tags/$major"
  echo "Moved $major to $tag"
fi
