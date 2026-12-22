#!/usr/bin/env bash
# Prints a Markdown report of the npm package size, for the pull request comment.
#
#   scripts/size-report.sh <dir> [<base-dir>]
#
# Measures what `npm pack` would publish from each directory (scripts are not
# run) and, when <base-dir> is given, shows the change.
set -euo pipefail

# stats <dir>  ->  "<packed bytes> <unpacked bytes> <files> <runtime deps>"
stats() {
  (cd "$1" && npm pack --dry-run --json --ignore-scripts 2>/dev/null | node -e '
    const [pack] = JSON.parse(require("fs").readFileSync(0, "utf8"));
    const pkg = require(process.cwd() + "/package.json");
    const deps = Object.keys(pkg.dependencies || {}).length;
    console.log([pack.size, pack.unpackedSize, pack.entryCount, deps].join(" "));
  ')
}

kb() { awk -v b="$1" 'BEGIN { printf "%.1f kB", b / 1000 }'; }
delta() { awk -v a="$1" -v b="$2" 'BEGIN { d = a - b; printf "%s%.1f kB", (d > 0 ? "+" : ""), d / 1000 }'; }
count_delta() { awk -v a="$1" -v b="$2" 'BEGIN { d = a - b; printf "%s%d", (d > 0 ? "+" : ""), d }'; }

read -r packed unpacked files deps < <(stats "${1:?usage: size-report.sh <dir> [<base-dir>]}")

# The base may not have a package yet (the PR that introduces it): then there is
# nothing to compare with, and we report the head alone.
base_stats=""
if [ -n "${2:-}" ]; then
  base_stats="$(stats "$2" 2>/dev/null || true)"
fi

echo '<!-- semantic-git-size -->'
echo '📦 **Package size** (what npm install downloads)'
echo

if [ -n "$base_stats" ]; then
  read -r bpacked bunpacked bfiles bdeps <<<"$base_stats"
  echo '|                      | This PR | Base | Change |'
  echo '| -------------------- | ------- | ---- | ------ |'
  echo "| Packed (tarball)     | $(kb "$packed") | $(kb "$bpacked") | $(delta "$packed" "$bpacked") |"
  echo "| Unpacked             | $(kb "$unpacked") | $(kb "$bunpacked") | $(delta "$unpacked" "$bunpacked") |"
  echo "| Files in the package | $files | $bfiles | $(count_delta "$files" "$bfiles") |"
  echo "| Runtime dependencies | $deps | $bdeps | $(count_delta "$deps" "$bdeps") |"
else
  echo '|                      | Size |'
  echo '| -------------------- | ---- |'
  echo "| Packed (tarball)     | $(kb "$packed") |"
  echo "| Unpacked             | $(kb "$unpacked") |"
  echo "| Files in the package | $files |"
  echo "| Runtime dependencies | $deps |"
  [ -z "${2:-}" ] || {
    echo
    echo '_The base branch has no package to compare with._'
  }
fi

if [ "$deps" -gt 0 ]; then
  echo
  echo '⚠️ This adds runtime dependencies. semantic-git is meant to stay at zero.'
fi
