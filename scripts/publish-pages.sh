#!/usr/bin/env bash
# Publishes the Jekyll source (see scripts/build-site.sh) to the gh-pages branch.
#
#   scripts/publish-pages.sh publish <site-dir> [<subdir>]
#       Without <subdir> the site becomes the root of the branch (previews in
#       PR-*/ are kept). With <subdir> only that directory is replaced.
#   scripts/publish-pages.sh remove <subdir>
#       Deletes a preview directory.
#
# Environment: PAGES_REMOTE (default: origin), PAGES_BRANCH (default: gh-pages)
set -euo pipefail

remote="${PAGES_REMOTE:-origin}"
branch="${PAGES_BRANCH:-gh-pages}"
action="${1:-}"
site="${2:-}"
subdir=""
case "$action" in
  publish) subdir="${3:-}" ;;
  remove)
    subdir="${2:-}"
    site=""
    ;;
  *)
    echo "usage: $0 publish <site-dir> [<subdir>] | remove <subdir>" >&2
    exit 2
    ;;
esac

if [ "$action" = "publish" ] && [ ! -f "$site/index.md" ] && [ ! -f "$site/index.html" ]; then
  echo "publish-pages: $site has no index.md or index.html" >&2
  exit 1
fi
if [ "$action" = "remove" ] && [ -z "$subdir" ]; then
  echo "publish-pages: refusing to remove the site root" >&2
  exit 2
fi
case "$subdir" in
  /* | *..*)
    echo "publish-pages: invalid subdir '$subdir'" >&2
    exit 2
    ;;
esac
[ -n "$site" ] && site="$(cd "$site" && pwd)"

export GIT_AUTHOR_NAME="github-actions[bot]" GIT_COMMITTER_NAME="github-actions[bot]"
export GIT_AUTHOR_EMAIL="41898282+github-actions[bot]@users.noreply.github.com"
export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

work="$(mktemp -d)"
# shellcheck disable=SC2329 # invoked through trap
cleanup() {
  git worktree remove --force "$work/wt" >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

# One publish attempt. Runs in a subshell with -e (see the loop below), so any
# failing step aborts the attempt instead of being reported as a success.
attempt() {
  git worktree remove --force "$work/wt" >/dev/null 2>&1 || true
  if git fetch -q "$remote" "+refs/heads/$branch:refs/remotes/$remote/$branch" 2>/dev/null; then
    git worktree add -q --detach "$work/wt" "refs/remotes/$remote/$branch"
  else
    # No gh-pages branch yet: start from an empty root commit.
    root="$(git commit-tree "$(git hash-object -t tree /dev/null)" -m "docs: initialise $branch")"
    git worktree add -q --detach "$work/wt" "$root"
  fi

  if [ "$action" = "remove" ]; then
    rm -rf "${work:?}/wt/${subdir:?}"
    message="docs: remove preview $subdir"
  elif [ -n "$subdir" ]; then
    mkdir -p "$work/wt/$subdir"
    # Jekyll only reads _config.yml at the site root, so previews do not need it.
    rsync -a --checksum --delete --exclude '/_config.yml' "$site/" "$work/wt/$subdir/"
    message="docs: publish preview $subdir"
  else
    rsync -a --checksum --delete --exclude '/.git' --exclude '/PR-*/' "$site/" "$work/wt/"
    message="docs: publish site"
  fi
  # GitHub Pages must run Jekyll: make sure no .nojekyll is left on the branch.
  rm -f "$work/wt/.nojekyll"

  git -C "$work/wt" add -A
  if git -C "$work/wt" diff --cached --quiet && git -C "$work/wt" rev-parse -q --verify HEAD^ >/dev/null 2>&1; then
    echo "publish-pages: nothing to publish"
    return 0
  fi
  git -C "$work/wt" commit -q -m "$message"
  # Push from the main repository so relative remotes and credentials resolve.
  git push -q "$remote" "$(git -C "$work/wt" rev-parse HEAD):refs/heads/$branch"
  echo "publish-pages: $message"
}

for i in 1 2 3 4 5; do
  set +e
  (
    set -e
    attempt
  )
  rc=$?
  set -e
  [ "$rc" -eq 0 ] && exit 0
  echo "publish-pages: attempt $i failed, retrying" >&2
  sleep $((i * 2))
done
echo "publish-pages: giving up" >&2
exit 1
