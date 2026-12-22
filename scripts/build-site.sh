#!/usr/bin/env bash
# Assembles the Jekyll source for the docs site into ./_site from the Markdown
# files in this repository. GitHub Pages renders it; nothing is built here.
#
#   scripts/build-site.sh            (version taken from package.json)
#   VERSION=1.2.3 scripts/build-site.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

version="${VERSION:-$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' package.json | head -n 1)}"
out="_site"
rm -rf "$out"
mkdir -p "$out/assets"

sed "s/__VERSION__/${version}/" site/_config.yml >"$out/_config.yml"
cp .github/preview.png "$out/assets/preview.png"

# page <source.md> <target.md> <title>
# Wraps the file in {% raw %} so Liquid leaves `${{ ... }}` examples alone.
page() {
  {
    printf -- '---\nlayout: default\ntitle: "%s"\n---\n{%% raw %%}\n' "$3"
    sed 's|\.github/preview\.png|assets/preview.png|g' "$1"
    printf '\n{%% endraw %%}\n'
  } >"$out/$2"
}

page README.md index.md "semantic-git"
page CHANGELOG.md CHANGELOG.md "Changelog"
page CONTRIBUTING.md CONTRIBUTING.md "Contributing"

echo "Built docs source for v${version} in $out"
