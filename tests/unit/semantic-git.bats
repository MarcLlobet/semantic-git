#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() { setup_repo; }

# --- non-ticket branches ------------------------------------------------------

@test "main branch, no message: 'feat: add feat'" {
  run git feat --allow-empty
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "feat: add feat" ]
}

@test "main branch, custom message" {
  run git fix --allow-empty any message
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "fix: any message" ]
}

@test "non-ticket branch name is not used as description" {
  checkout my-feature
  run git chore --allow-empty
  [ "$(last_message)" = "chore: add chore" ]
}

# --- ticket branches ----------------------------------------------------------

@test "ticket branch with '/', no message: uses branch description" {
  checkout TAG-123/branch-desc
  run git chore --allow-empty
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "chore(TAG-123): branch desc" ]
}

@test "ticket branch with '_' separator" {
  checkout XY-56789_another-good-example
  run git feat --allow-empty
  [ "$(last_message)" = "feat(XY-56789): another good example" ]
}

@test "ticket branch, custom message wins over branch description" {
  checkout TAG-123/branch-desc
  run git test --allow-empty any message
  [ "$(last_message)" = "test(TAG-123): any message" ]
}

@test "ticket branch without description falls back to 'add <type>'" {
  checkout TAG-123
  run git refactor --allow-empty
  [ "$(last_message)" = "refactor(TAG-123): add refactor" ]
}

@test "alphanumeric project keys are recognised" {
  checkout AB2-7/thing
  run git feat --allow-empty
  [ "$(last_message)" = "feat(AB2-7): thing" ]
}

# --- every command ------------------------------------------------------------

@test "all commands use their own type" {
  for t in feat fix chore test refactor docs style perf build ci; do
    run git "$t" --dry-run
    [ "$status" -eq 0 ]
    [ "$output" = "$t: add $t" ]
  done
}

# --- options ------------------------------------------------------------------

@test "--dry-run prints the message and does not commit" {
  checkout TAG-1/some-thing
  before="$(git rev-parse HEAD)"
  run git feat --dry-run
  [ "$status" -eq 0 ]
  [ "$output" = "feat(TAG-1): some thing" ]
  [ "$(git rev-parse HEAD)" = "$before" ]
}

@test "git options are passed through (-a stages tracked changes)" {
  echo one >file && git add file && git commit -q -m "add file"
  echo two >file
  run git fix -a "update file"
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "fix: update file" ]
  [ -z "$(git status --porcelain)" ]
}

@test "--amend is passed through and rewrites the last commit" {
  git feat --allow-empty first
  count="$(git rev-list --count HEAD)"
  run git fix --amend --allow-empty second
  [ "$status" -eq 0 ]
  [ "$(git rev-list --count HEAD)" = "$count" ]
  [ "$(last_message)" = "fix: second" ]
}

@test "-- lets the message start with a dash" {
  run git fix --allow-empty -- -weird message
  [ "$(last_message)" = "fix: -weird message" ]
}

@test "-h shows usage and exits 0" {
  run git feat -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage: git feat"* ]] || false
}

@test "--version matches package.json" {
  run git feat --version
  [ "$status" -eq 0 ]
  expected="$(sed -n 's/.*"version": "\(.*\)".*/\1/p' "$REPO_ROOT/package.json")"
  [ "$output" = "semantic-git $expected" ]
}

@test "custom ticket pattern via SEMANTIC_GIT_TICKET_PATTERN" {
  checkout 42-fix-login
  export SEMANTIC_GIT_TICKET_PATTERN='^[0-9]+'
  run git fix --dry-run
  [ "$output" = "fix(42): fix login" ]
}

# --- edge cases ---------------------------------------------------------------

@test "detached HEAD behaves like a non-ticket branch" {
  git checkout -q --detach
  run git feat --dry-run
  [ "$output" = "feat: add feat" ]
}

@test "outside a git repository fails with a clear error" {
  cd "$BATS_TEST_TMPDIR"
  mkdir plain && cd plain
  run git semantic commit feat
  [ "$status" -ne 0 ]
  [[ "$output" == *"not a git repository"* ]] || false
}

@test "works through a symlink (as installed by Homebrew/npm)" {
  # Git Bash copies instead of linking; Windows uses install.sh shims / npm .cmd shims.
  case "$OSTYPE" in msys* | cygwin*) skip "symlinks are not available in Git Bash by default" ;; esac
  mkdir -p "$BATS_TEST_TMPDIR/linked"
  ln -s "$REPO_ROOT/bin/git-semantic" "$BATS_TEST_TMPDIR/linked/git-semantic"
  run "$BATS_TEST_TMPDIR/linked/git-semantic" commit feat --dry-run
  [ "$status" -eq 0 ]
  [ "$output" = "feat: add feat" ]
}
