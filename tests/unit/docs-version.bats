#!/usr/bin/env bats

# The docs and the README tell people to write "uses: MarcLlobet/semantic-git@vN".
# N is the major of the latest release: when a new major comes out, they must follow.

source "$BATS_TEST_DIRNAME/../test_helper.bash"

# The N of every "semantic-git@vN" written in the docs, the README and the story.
referenced_majors() {
  git -C "$REPO_ROOT" grep -ho 'semantic-git@v[0-9]*' -- README.md docs ':!docs/.vitepress/dist' |
    sed 's/.*@v//' | sort -u
}

@test "docs: every mention of the Action uses the same major" {
  run referenced_majors
  [ "$status" -eq 0 ]
  [ -n "$output" ]
  [ "$(printf '%s\n' "$output" | wc -l)" -eq 1 ]
}

@test "docs: the Action's major is the one of the latest release" {
  latest="$(git -C "$REPO_ROOT" tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -n 1)"
  [ -n "$latest" ] || skip "no release tag here: fetch the tags to run this test"
  major="${latest#v}"
  major="${major%%.*}"
  run referenced_majors
  [ "$output" = "$major" ] || {
    echo "the docs say @v$output, the latest release is $latest: replace @v$output with @v$major" >&2
    false
  }
}
