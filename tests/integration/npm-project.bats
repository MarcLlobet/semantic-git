#!/usr/bin/env bats
# Installs the real npm tarball into a throwaway project and uses it the way a
# team member would: `npm install` aligns git, then commits are checked.

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup_file() {
  export PACK_DIR="$BATS_FILE_TMPDIR/pack"
  mkdir -p "$PACK_DIR"
  (cd "$REPO_ROOT" && npm pack --silent --pack-destination "$PACK_DIR" >/dev/null)
  TARBALL="$(ls "$PACK_DIR"/semantic-git-*.tgz)"
  # Native Windows npm cannot resolve MSYS paths like /tmp/..., give it C:/...
  if command -v cygpath >/dev/null 2>&1; then TARBALL="$(cygpath -m "$TARBALL")"; fi
  export TARBALL
}

setup() {
  setup_repo
  git commit -q --allow-empty --amend -m "chore: initial" # initial commit must conform
  cat >package.json <<JSON
{
  "name": "demo-project",
  "version": "1.0.0",
  "private": true,
  "scripts": { "prepare": "git semantic setup" },
  "devDependencies": { "semantic-git": "file:$TARBALL" }
}
JSON
  printf 'node_modules\n' >.gitignore
  printf '[types]\nfeat\nfix\nchore\nfeed  Changes to the content feed\n' >.semantic-git
  npm install --no-audit --no-fund --loglevel=error >/dev/null
  # From here on use only what npm installed, never the repo's own bin/.
  export PATH="$PWD/node_modules/.bin:$(path_without_repo_bin)"
}

@test "package contents: executables and libraries ship, dev files do not" {
  # cd first: GNU tar treats "C:/..." as a remote host name on Windows.
  run bash -c 'cd "$(dirname "$1")" && tar -tzf "$(basename "$1")"' _ "$TARBALL"
  [[ "$output" == *"package/bin/git-semantic"* ]] || false
  [[ "$output" == *"package/config/default.semantic-git"* ]] || false
  # the git <type> commands are generated from .semantic-git, never shipped
  [[ "$output" != *"package/bin/git-feat"* ]] || false
  [[ "$output" == *"package/lib/semantic-git.sh"* ]] || false
  [[ "$output" == *"package/lib/semantic-check.sh"* ]] || false
  [[ "$output" != *"package/tests/"* ]] || false
  [[ "$output" != *"package/.github/"* ]] || false
}

@test "npm installs only git-semantic; prepare generates the git <type> commands" {
  [ "$(ls node_modules/.bin | grep '^git-' | tr '\n' ' ')" = "git-semantic " ] ||
    [ "$(ls node_modules/.bin | grep '^git-' | grep -v '\.\(cmd\|ps1\)$' | tr '\n' ' ')" = "git-semantic " ]
  run git semantic --version
  [[ "$output" == semantic-git\ * ]] || false
  run git feat --version
  [ "$status" -eq 0 ]
  [[ "$output" == semantic-git\ * ]] || false
  # the generated commands call the installed package, not a global one
  grep -q "node_modules/semantic-git/bin/git-semantic" .git/semantic-git/bin/git-feat
}

@test "only the configured types get a command" {
  [ "$(ls .git/semantic-git/bin | tr '\n' ' ')" = "git-chore git-feat git-feed git-fix " ]
  run git perf --dry-run
  [ "$status" -ne 0 ]
  [[ "$output" == *"not a git command"* ]] || false
}

@test "the prepare script installs the commit-msg hook" {
  run git semantic hooks status
  [ "$status" -eq 0 ]
  [ -x .git/hooks/commit-msg ]
}

@test "hook rejects a non-conforming commit and accepts a conforming one" {
  run git commit --allow-empty -m "random message"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Invalid commit message"* ]] || false
  run git commit --allow-empty -m "fix: proper message"
  [ "$status" -eq 0 ]
}

@test "the hook still works from a shell without node_modules/.bin on PATH" {
  PATH="$(path_without "$REPO_ROOT/bin" "$PWD/node_modules/.bin")"
  # git itself must still be found, or the commit would fail for the wrong reason
  command -v git >/dev/null
  if command -v git-semantic >/dev/null; then false; fi
  run git commit --allow-empty -m "nope"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Invalid commit message"* ]] || false
}

@test "git <type> works end to end on a ticket branch" {
  checkout ABC-42/improve-search
  run git feat --allow-empty
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "feat(ABC-42): improve search" ]
  run git semantic check HEAD~1..HEAD
  [ "$status" -eq 0 ]
}

@test "a committed .semantic-git config is enforced for everyone" {
  printf '[types]\nfeat\n[ticket]\n  required = true\n' >.semantic-git
  run git commit --allow-empty -m "feat: no ticket"
  [ "$status" -ne 0 ]
  checkout ABC-1/with-ticket
  run git commit --allow-empty -m "feat(ABC-1): has ticket"
  [ "$status" -eq 0 ]
}

@test "CI-style check of a pull request range fails on a bad commit" {
  base="$(git rev-parse HEAD)"
  git commit -q --no-verify --allow-empty -m "feat: good one"
  git commit -q --no-verify --allow-empty -m "sneaky bad one"
  run git semantic check "$base..HEAD"
  [ "$status" -eq 1 ]
  [[ "$output" == *"sneaky bad one"* ]] || false
}

@test "prepare also creates commands for custom types, usable outside npm scripts" {
  # a shell that does not have node_modules/.bin on its PATH
  PATH="$(path_without "$REPO_ROOT/bin" "$PWD/node_modules/.bin")"
  run git feed --allow-empty "add rss"
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "feed: add rss" ]
}

@test "the same .semantic-git is what CI checks: custom types pass, others fail" {
  echo "feed: add rss" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "nope: add rss" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}
