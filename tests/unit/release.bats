#!/usr/bin/env bats
# The release a range of commits calls for, from the "release" of each type. The
# GitHub Action shows it for a pull request; publishing is left to release tools.

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  setup_repo
  rm .semantic-git
  printf '%s\n' '{"types":{"feat":{"description":"New features","release":"minor"},"fix":{"description":"Bug fixes","release":"patch"},"docs":{"description":"Documentation"}}}' >.semantic-git.json
  git add -A && git commit -q -m "docs: config" && git tag v1.4.2
}

c() { git commit -q --allow-empty --no-verify -m "$1" ${2:+-m "$2"}; }

# level [<subject>]: the release of the commits since v1.4.2
level() {
  bash -c "source '$REPO_ROOT/lib/semantic-git.sh'; source '$REPO_ROOT/lib/semantic-check.sh'; source '$REPO_ROOT/lib/semantic-release.sh'; semantic_release_level v1.4.2..HEAD \"\$1\"" _ "${1:-}"
}

@test "release: no commit of a type with a release calls for none" {
  c "docs: explain install"
  [ "$(level)" = none ]
}

@test "release: the highest level wins" {
  c "fix: one"
  [ "$(level)" = patch ]
  c "feat: two"
  [ "$(level)" = minor ]
}

@test "release: a breaking change is major, with ! or a footer" {
  c "fix!: drop node 16"
  [ "$(level)" = major ]
  git tag -f v1.4.2 >/dev/null
  c "fix: x" "BREAKING CHANGE: the config moved"
  [ "$(level)" = major ]
}

@test "release: a type without release, or with an unknown one, calls for none" {
  printf '%s\n' '{"types":{"feat":{"release":"huge"},"docs":{}}}' >.semantic-git.json
  c "feat: x"
  c "docs: y"
  [ "$(level)" = none ]
}

@test "release: types not in the config and merges don't count" {
  c "chore: not listed"
  git switch -q -c topic && c "fix: on a branch" && git switch -q -
  git merge -q --no-ff --no-verify topic -m "Merge branch 'topic'"
  [ "$(level)" = patch ]
}

@test "release: a subject that isn't a commit yet counts, like a pull request title" {
  c "fix: one"
  [ "$(level "feat: the title")" = minor ]
  [ "$(level "not conventional")" = patch ]
}
