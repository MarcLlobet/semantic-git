#!/usr/bin/env bats
# semantic-release with "extends": "semantic-git/semantic-release": the release
# each type calls for, and its section in the notes.

load helper

setup() {
  make_project semantic-release
  # The shared config's own plugins, minus npm and github, which need tokens
  cat >.releaserc.js <<'JS'
const semanticGit = require("semantic-git/semantic-release");
module.exports = {
  extends: "semantic-git/semantic-release",
  branches: ["main"],
  plugins: [semanticGit.commitAnalyzer, semanticGit.releaseNotesGenerator],
};
JS
}

# sr: semantic-release in a clean environment. In GitHub Actions it would read the
# branch of the CI run (refs/pull/N/merge) instead of the test repository's main.
sr() { env -i PATH="$PATH" HOME="$HOME" "$BIN/semantic-release" "$@"; }

# release: the output of a dry run, which decides but publishes nothing
release() { sr --dry-run --no-ci 2>&1; }

next_version() { release | sed -n 's/.*The next release version is \([0-9.]*\).*/\1/p'; }

@test "semantic-release: fix is a patch" {
  c "fix: handle null"
  push
  [ "$(next_version)" = "1.4.3" ]
}

@test "semantic-release: feat is a minor" {
  c "fix: handle null"
  c "feat: dark mode"
  push
  [ "$(next_version)" = "1.5.0" ]
}

@test "semantic-release: a type of your own follows its release" {
  c "feed: add rss"
  push
  [ "$(next_version)" = "1.5.0" ]
}

@test "semantic-release: a type with no release makes none" {
  c "docs: explain install"
  push
  run release
  [[ "$output" == *"There are no relevant changes"* ]] || false
  [ -z "$(next_version)" ]
}

@test "semantic-release: a breaking change is major, with ! or a footer" {
  c "docs!: drop the old guide"
  push
  [ "$(next_version)" = "2.0.0" ]
  git tag v2.0.0 && git push -q origin v2.0.0
  c "fix: x" "BREAKING CHANGE: the config moved"
  push
  [ "$(next_version)" = "3.0.0" ]
}

@test "semantic-release: the notes use the descriptions, without the types with no release" {
  c "feat: dark mode"
  c "fix(ABC-123): handle null"
  c "docs: explain install"
  push
  # the notes come after this line of the log
  run bash -c "env -i PATH=\"\$PATH\" HOME=\"\$HOME\" \"$BIN/semantic-release\" --dry-run --no-ci 2>&1 | sed -n '/Release note for version/,\$p'"
  [[ "$output" == *"Release note for version 1.5.0"* ]] || false
  [[ "$output" == *"### Features"* ]] || false
  [[ "$output" == *"dark mode"* ]] || false
  [[ "$output" == *"### Bug fixes"* ]] || false
  [[ "$output" == *"ABC-123"* ]] || false
  [[ "$output" != *"explain install"* ]] || false
}

@test "semantic-release: the shared config alone has semantic-release's default plugins" {
  run node -e '
    const c = require("semantic-git/semantic-release");
    const names = c.plugins.map((p) => (Array.isArray(p) ? p[0] : p));
    if (names.join(" ") !== "@semantic-release/commit-analyzer @semantic-release/release-notes-generator @semantic-release/npm @semantic-release/github") process.exit(1);
  '
  [ "$status" -eq 0 ]
}

@test "semantic-release: semantic-git's own .semantic-git.json works too" {
  cp "$REPO_ROOT/.semantic-git.json" .semantic-git.json
  git commit -q -am "chore: use semantic-git's own types"
  git tag -f v1.4.2 >/dev/null
  c "chore: tidy"
  c "perf: faster check"
  push
  git push -q -f origin v1.4.2
  [ "$(next_version)" = "1.4.3" ]
}
