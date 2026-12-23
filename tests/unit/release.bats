#!/usr/bin/env bats
# git semantic next, changelog and level: the release each type calls for.

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  setup_repo
  rm .semantic-git
  printf '%s\n' '{"types":{"feat":{"description":"New features","release":"minor"},"fix":{"description":"Bug fixes","release":"patch"},"docs":{"description":"Documentation"}}}' >.semantic-git.json
  git add -A && git commit -q -m "docs: config" && git tag v1.4.2
}

c() { git commit -q --allow-empty --no-verify -m "$1" ${2:+-m "$2"}; }

@test "release: no commit since the tag calls for none" {
  c "docs: explain install"
  run git semantic next
  [ "$status" -eq 0 ]
  [ -z "$(git semantic next 2>/dev/null)" ]
  [[ "$output" == *"no release"* ]] || false
  [ "$(git semantic level)" = none ]
}

@test "release: the highest level wins" {
  c "fix: one"
  [ "$(git semantic next 2>/dev/null)" = "1.4.3" ]
  c "feat: two"
  [ "$(git semantic next 2>/dev/null)" = "1.5.0" ]
  [ "$(git semantic level)" = minor ]
}

@test "release: a breaking change is major, with ! or a footer" {
  c "fix!: drop node 16"
  [ "$(git semantic next 2>/dev/null)" = "2.0.0" ]
  git tag v2.0.0
  c "fix: x" "BREAKING CHANGE: the config moved"
  [ "$(git semantic next 2>/dev/null)" = "3.0.0" ]
}

@test "release: a type without release, or with an unknown one, calls for none" {
  printf '%s\n' '{"types":{"feat":{"release":"huge"},"docs":{}}}' >.semantic-git.json
  c "feat: x"
  c "docs: y"
  [ "$(git semantic level)" = none ]
}

@test "release: types not in the config and merges don't count" {
  c "chore: not listed"
  git switch -q -c topic && c "fix: on a branch" && git switch -q -
  git merge -q --no-ff --no-verify topic -m "Merge branch 'topic'"
  [ "$(git semantic level)" = patch ]
}

@test "release: without a tag, from 0.0.0 and all the history" {
  git tag -d v1.4.2 >/dev/null
  c "feat: first"
  [ "$(git semantic next 2>/dev/null)" = "0.1.0" ]
}

@test "release: the reasons go to stderr, per type" {
  c "feat: a"
  c "feat: b"
  c "fix: c"
  run git semantic next
  [[ "$output" == *"minor release, from v1.4.2"* ]] || false
  [[ "$output" == *"minor  feat       2 commit(s)"* ]] || false
  [[ "$output" == *"patch  fix        1 commit(s)"* ]] || false
}

@test "release: level --subject counts a pull request title too" {
  c "fix: a"
  [ "$(git semantic level --subject 'feat: the title')" = minor ]
  [ "$(git semantic level --subject 'not a type: x')" = patch ]
}

@test "release: the changelog groups by type, in the config's order, with tickets" {
  c "fix(ABC-1): handle null"
  c "feat(ABC-2): add login"
  c "docs: explain install"
  c "feat!: drop node 16"
  run git semantic changelog
  [ "$status" -eq 0 ]
  [[ "${lines[0]}" == "## 2.0.0 ("* ]] || false
  [[ "$output" == *"### Breaking changes"*"- drop node 16"* ]] || false
  [[ "$output" == *"### New features"*"- add login (ABC-2)"*"### Bug fixes"*"- handle null (ABC-1)"*"### Documentation"*"- explain install"* ]] || false
}

@test "release: a range can be given" {
  c "feat: a"
  c "fix: b"
  [ "$(git semantic level HEAD~1..HEAD)" = patch ]
}
