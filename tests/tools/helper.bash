# End-to-end tests with the release tools themselves: each test makes a repository
# with a .semantic-git.json and commits, runs the real tool on it, and checks what
# the tool decided. Each tool is installed on its own in tests/tools/<tool> (see
# scripts/install-tools.sh), as a user's project would have it, and semantic-git
# is linked in as an installed package, so "semantic-git/..." resolves the same.

REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
export REPO_ROOT

# make_project: a repository at version 1.4.2 (tag v1.4.2) whose types are
#   feat (minor), fix (patch), feed (minor, a type of its own), docs (no release)
# with a bare clone as its origin, so that tools that push can check they may.
# make_project <tool>: with that tool's node_modules; its commands are in $BIN.
make_project() {
  local modules="$REPO_ROOT/tests/tools/$1/node_modules"
  [ -d "$modules" ] || {
    echo "$1 isn't installed: run scripts/install-tools.sh" >&2
    return 1
  }
  BIN="$modules/.bin"
  PROJECT="$BATS_TEST_TMPDIR/project"
  mkdir -p "$PROJECT/node_modules"
  cd "$PROJECT" || return 1
  local entry
  for entry in "$modules"/* "$modules"/.bin; do
    ln -s "$entry" "node_modules/${entry##*/}"
  done
  ln -s "$REPO_ROOT" node_modules/semantic-git
  git init -q -b main
  git config user.name "Test"
  git config user.email "test@example.com"
  git config commit.gpgsign false
  cat >.semantic-git.json <<'JSON'
{
  "types": {
    "feat": { "description": "Features", "release": "minor" },
    "fix": { "description": "Bug fixes", "release": "patch" },
    "feed": { "description": "Feed", "release": "minor" },
    "docs": { "description": "Documentation" }
  }
}
JSON
  printf '%s\n' '{ "name": "project", "version": "1.4.2", "private": true }' >package.json
  printf 'node_modules\n' >.gitignore
  git add -A
  git commit -q -m "docs: start"
  git tag v1.4.2
  git clone -q --bare . "$BATS_TEST_TMPDIR/origin.git"
  git remote add origin "file://$BATS_TEST_TMPDIR/origin.git"
  git fetch -q origin
  git branch -q -u origin/main
}

# c <subject> [<body>]: an empty commit
c() { git commit -q --allow-empty -m "$1" ${2:+-m "$2"}; }

# push the commits, as a merge to main would
push() { git push -q origin main; }
