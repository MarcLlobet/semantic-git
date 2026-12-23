#!/usr/bin/env bats
# commitlint with require("semantic-git/commitlint"): only the types in
# .semantic-git.json pass, as with semantic-git's own commit hook.

load helper

setup() {
  make_project commitlint
  printf '%s\n' 'module.exports = require("semantic-git/commitlint");' >commitlint.config.js
}

lint() { printf '%s\n' "$1" | "$BIN/commitlint"; }

@test "commitlint: a type in the list passes, with or without a scope" {
  run lint "feat: dark mode"
  [ "$status" -eq 0 ]
  run lint "fix(ABC-123): handle null"
  [ "$status" -eq 0 ]
  run lint "feed: add rss"
  [ "$status" -eq 0 ]
}

@test "commitlint: a type that isn't in the list fails, and commitlint lists them" {
  run lint "chore: update deps"
  [ "$status" -ne 0 ]
  [[ "$output" == *"type must be one of [feat, fix, feed, docs]"* ]] || false
}

@test "commitlint: a message without a type fails" {
  run lint "fixed stuff"
  [ "$status" -ne 0 ]
  [[ "$output" == *"type may not be empty"* ]] || false
}

@test "commitlint: a change to the list is picked up" {
  jq '.types.chore = "Maintenance"' .semantic-git.json >tmp && mv tmp .semantic-git.json
  run lint "chore: update deps"
  [ "$status" -eq 0 ]
}

@test "commitlint: semantic-git and commitlint agree on every message" {
  for message in "feat: a" "fix(ABC-1): b" "docs!: c" "chore: d" "Feat: e" "no type"; do
    printf '%s\n' "$message" >msg
    "$REPO_ROOT/bin/git-semantic" check-message msg >/dev/null 2>&1 && ours=pass || ours=fail
    lint "$message" >/dev/null 2>&1 && theirs=pass || theirs=fail
    echo "$message: semantic-git $ours, commitlint $theirs"
    [ "$ours" = "$theirs" ]
  done
}
