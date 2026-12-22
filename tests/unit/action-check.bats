#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  setup_repo
  git commit -q --allow-empty -m "not conventional"
  ACTION="$REPO_ROOT/scripts/action-check.sh"
}

@test "action: a bad commit or a bad title fails" {
  run bash "$ACTION"
  [ "$status" -eq 1 ]
  COMMITS=false TITLE="bad title" run bash "$ACTION"
  [ "$status" -eq 1 ]
  COMMITS=false TITLE="feat: good title" run bash "$ACTION"
  [ "$status" -eq 0 ]
}

@test "action: checks the pull request range by default" {
  git update-ref refs/remotes/origin/main HEAD
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "fix: two"
  BASE_REF=main run bash "$ACTION"
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 commit(s)"* ]] || false
}

@test "action: [skip] in the pull request title turns the whole check off" {
  for title in "[skip] try something" "try something [SKIP]"; do
    PR_TITLE="$title" run bash "$ACTION"
    [ "$status" -eq 0 ]
    [[ "$output" == *"nothing to check"* ]] || false
  done
}

@test "action: skip without the brackets is just a word" {
  PR_TITLE="feat: skip empty rows" run bash "$ACTION"
  [ "$status" -eq 1 ]
}
