#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  setup_repo
  ACTION="$REPO_ROOT/scripts/action-check.sh"
}

@test "action: outside a pull request, a bad commit fails and a good one passes" {
  git commit -q --allow-empty -m "not conventional"
  run bash "$ACTION"
  [ "$status" -eq 1 ]
  git commit -q --allow-empty -m "feat: fine"
  run bash "$ACTION"
  [ "$status" -eq 0 ]
}

@test "action: the pull request title is checked on its own" {
  git commit -q --allow-empty -m "feat: fine"
  git update-ref refs/remotes/origin/main HEAD~1
  BASE_REF=main HEAD_SHA="$(git rev-parse HEAD)" PR_TITLE="bad title" run bash "$ACTION"
  [ "$status" -eq 1 ]
  [[ "$output" == *'Invalid commit message: "bad title"'* ]] || false
  BASE_REF=main HEAD_SHA="$(git rev-parse HEAD)" PR_TITLE="feat: good title" run bash "$ACTION"
  [ "$status" -eq 0 ]
}

@test "action: checks exactly the pull request's commits" {
  git commit -q --allow-empty -m "not conventional, but on main"
  git update-ref refs/remotes/origin/main HEAD
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "fix: two"
  BASE_REF=main HEAD_SHA="$(git rev-parse HEAD)" run bash "$ACTION"
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 commit(s)"* ]] || false
}

@test "action: from a checkout of one commit, it fetches what it needs" {
  git commit -q --allow-empty -m "not conventional, but on main"
  git clone -q --bare . "$BATS_TEST_TMPDIR/origin.git"
  git switch -q -c ABC-1/thing
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "bad: two"
  git push -q "$BATS_TEST_TMPDIR/origin.git" ABC-1/thing
  head="$(git rev-parse HEAD)"
  # what actions/checkout does: one commit, no other branch
  git clone -q --depth=1 --no-single-branch --branch ABC-1/thing "file://$BATS_TEST_TMPDIR/origin.git" "$BATS_TEST_TMPDIR/ci"
  cd "$BATS_TEST_TMPDIR/ci"
  git update-ref -d refs/remotes/origin/main
  BASE_REF=main HEAD_SHA="$head" run bash "$ACTION"
  [ "$status" -eq 1 ]
  [[ "$output" == *"1 of 2 commit(s)"* ]] || false
  [[ "$output" == *'"bad: two"'* ]] || false
}

@test "action: [skip] in the pull request title turns the whole check off" {
  git commit -q --allow-empty -m "not conventional"
  for title in "[skip] try something" "try something [SKIP]"; do
    PR_TITLE="$title" run bash "$ACTION"
    [ "$status" -eq 0 ]
    [[ "$output" == *"nothing to check"* ]] || false
  done
}

@test "action: skip without the brackets is just a word" {
  git commit -q --allow-empty -m "not conventional"
  PR_TITLE="feat: skip empty rows" run bash "$ACTION"
  [ "$status" -eq 1 ]
}

@test "action: it has no inputs" {
  run grep -q '^inputs:' "$REPO_ROOT/action.yml"
  [ "$status" -eq 1 ]
}
