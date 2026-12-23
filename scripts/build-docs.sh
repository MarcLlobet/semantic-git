#!/usr/bin/env bash
# Builds the docs site with VitePress.
#
#   scripts/build-docs.sh <source> <base> <out> [<version>]
#
# <source> is a checkout of this repository (a release, or ".") and <base> the
# path the site is served at: /semantic-git/ for a release, /semantic-git/PR-12/
# for a preview. <version> defaults to the source's package.json version. A
# source without the VitePress docs (releases before them) falls back to ".".
set -euo pipefail

source_dir="${1:?usage: build-docs.sh <source> <base> <out> [<version>]}"
base="${2:?missing <base>}"
out="${3:?missing <out>}"

if [ ! -d "$source_dir/docs/.vitepress" ]; then
  echo "$source_dir has no VitePress docs: building the current ones instead"
  source_dir="."
fi
version="${4:-$(node -p "require('./$source_dir/package.json').version")}"

(
  cd "$source_dir"
  npm ci --no-audit --no-fund --loglevel=error
  # The schema that .semantic-git.json files point at, served with the docs.
  [ ! -f schema.json ] || cp schema.json docs/public/schema.json
  DOCS_BASE="$base" DOCS_VERSION="$version" npx vitepress build docs
)
rm -rf "$out"
cp -R "$source_dir/docs/.vitepress/dist" "$out"
echo "built v${version} at ${base} into ${out}"
