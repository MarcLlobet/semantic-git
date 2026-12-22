#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  command -v rsync >/dev/null 2>&1 || skip "rsync not available (maintainer tool, runs on Linux CI)"
  setup_repo
  git init -q --bare "$BATS_TEST_TMPDIR/remote.git"
  git remote add origin "$BATS_TEST_TMPDIR/remote.git"
  PUBLISH="$REPO_ROOT/scripts/publish-pages.sh"
  site() { # site <dir> <content>
    rm -rf "$1" && mkdir -p "$1/docs" && echo "$2" >"$1/index.html" && echo "$2" >"$1/docs/index.html"
  }
}

files_on_pages() {
  rm -rf "$BATS_TEST_TMPDIR/check"
  git clone -q --branch gh-pages "$BATS_TEST_TMPDIR/remote.git" "$BATS_TEST_TMPDIR/check"
  (cd "$BATS_TEST_TMPDIR/check" && find . -path ./.git -prune -o -type f -print | sort)
}

@test "first publish creates the gh-pages branch with the site and no .nojekyll" {
  site "$BATS_TEST_TMPDIR/s1" one
  run "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  [ "$status" -eq 0 ]
  run files_on_pages
  [[ "$output" == *"./index.html"* ]]
  [[ "$output" == *"./docs/index.html"* ]]
  [[ "$output" != *".nojekyll"* ]]
}

@test "a leftover .nojekyll is removed so Jekyll runs" {
  site "$BATS_TEST_TMPDIR/s1" one
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  git clone -q --branch gh-pages "$BATS_TEST_TMPDIR/remote.git" "$BATS_TEST_TMPDIR/fix"
  (cd "$BATS_TEST_TMPDIR/fix" && touch .nojekyll && git add -A && git commit -q -m "add nojekyll" && git push -q origin gh-pages)
  run "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1" PR-3
  [ "$status" -eq 0 ]
  run files_on_pages
  [[ "$output" != *".nojekyll"* ]]
}

@test "previews do not carry _config.yml, the root does" {
  site "$BATS_TEST_TMPDIR/s1" one
  echo "title: x" >"$BATS_TEST_TMPDIR/s1/_config.yml"
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1" PR-5
  run files_on_pages
  [[ "$output" == *"./_config.yml"* ]]
  [[ "$output" != *"PR-5/_config.yml"* ]]
}

@test "previews live in their own folder and survive a root publish" {
  site "$BATS_TEST_TMPDIR/s1" one
  site "$BATS_TEST_TMPDIR/pr" preview
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/pr" PR-7
  site "$BATS_TEST_TMPDIR/s2" two
  run "$PUBLISH" publish "$BATS_TEST_TMPDIR/s2"
  [ "$status" -eq 0 ]
  run files_on_pages
  [[ "$output" == *"./PR-7/index.html"* ]]
  [ "$(git --git-dir="$BATS_TEST_TMPDIR/remote.git" show gh-pages:index.html)" = "two" ]
  [ "$(git --git-dir="$BATS_TEST_TMPDIR/remote.git" show gh-pages:PR-7/index.html)" = "preview" ]
}

@test "a root publish removes files that no longer exist in the site" {
  site "$BATS_TEST_TMPDIR/s1" one
  echo old >"$BATS_TEST_TMPDIR/s1/old.html"
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  site "$BATS_TEST_TMPDIR/s2" two
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s2"
  run files_on_pages
  [[ "$output" != *"old.html"* ]]
}

@test "remove deletes only the given preview" {
  site "$BATS_TEST_TMPDIR/s1" one
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1" PR-1
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1" PR-2
  run "$PUBLISH" remove PR-1
  [ "$status" -eq 0 ]
  run files_on_pages
  [[ "$output" != *"PR-1/"* ]]
  [[ "$output" == *"PR-2/index.html"* ]]
  [[ "$output" == *"./index.html"* ]]
}

@test "publishing identical content is a no-op" {
  site "$BATS_TEST_TMPDIR/s1" one
  "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  run "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1"
  [ "$status" -eq 0 ]
  [[ "$output" == *"nothing to publish"* ]]
}

@test "refuses to remove the root, bad subdirs and sites without index.html" {
  run "$PUBLISH" remove ""
  [ "$status" -eq 2 ]
  site "$BATS_TEST_TMPDIR/s1" one
  run "$PUBLISH" publish "$BATS_TEST_TMPDIR/s1" ../evil
  [ "$status" -eq 2 ]
  mkdir "$BATS_TEST_TMPDIR/empty"
  run "$PUBLISH" publish "$BATS_TEST_TMPDIR/empty"
  [ "$status" -eq 1 ]
}
