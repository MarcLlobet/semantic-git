#!/usr/bin/env bats
# commit-and-tag-version with require("semantic-git/conventional-changelog"):
# the sections of the changelog come from .semantic-git.json. The version is the
# tool's own: feat is minor, a breaking change major, any other type patch.

load helper

setup() {
  make_project commit-and-tag-version
  printf '%s\n' 'module.exports = require("semantic-git/conventional-changelog");' >.versionrc.js
}

release() { "$BIN/commit-and-tag-version" --dry-run 2>&1; }

@test "commit-and-tag-version: feat is a minor, fix a patch" {
  c "fix: handle null"
  run release
  [[ "$output" == *"from 1.4.2 to 1.4.3"* ]] || false
  c "feat: dark mode"
  run release
  [[ "$output" == *"from 1.4.2 to 1.5.0"* ]] || false
}

@test "commit-and-tag-version: the changelog uses the descriptions, without the types with no release" {
  c "feat: dark mode"
  c "fix(ABC-123): handle null"
  c "docs: explain install"
  run release
  [[ "$output" == *"### Features"* ]] || false
  [[ "$output" == *"### Bug fixes"* ]] || false
  [[ "$output" == *"ABC-123"* ]] || false
  [[ "$output" != *"explain install"* ]] || false
}

@test "commit-and-tag-version: a type of your own is in the changelog, but only as a patch" {
  c "feed: add rss"
  run release
  [[ "$output" == *"### Feed"* ]] || false
  [[ "$output" == *"from 1.4.2 to 1.4.3"* ]] || false
}

@test "commit-and-tag-version: a breaking change is major" {
  c "fix!: drop node 18"
  run release
  [[ "$output" == *"from 1.4.2 to 2.0.0"* ]] || false
}
