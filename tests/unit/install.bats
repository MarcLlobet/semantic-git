#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  export PREFIX="$BATS_TEST_TMPDIR/prefix"
}

@test "install.sh installs commands that work from PATH" {
  run "$REPO_ROOT/install.sh"
  [ "$status" -eq 0 ]
  [ -x "$PREFIX/bin/git-feat" ]

  setup_repo
  export PATH="$PREFIX/bin:/usr/bin:/bin:/usr/local/bin:/opt/homebrew/bin"
  run git feat --dry-run
  [ "$status" -eq 0 ]
  [ "$output" = "feat: add feat" ]
}

@test "install.sh --uninstall removes everything it installed" {
  "$REPO_ROOT/install.sh"
  run "$REPO_ROOT/install.sh" --uninstall
  [ "$status" -eq 0 ]
  [ ! -e "$PREFIX/bin/git-feat" ]
  [ ! -d "$PREFIX/share/semantic-git" ]
}

@test "install.sh is idempotent" {
  "$REPO_ROOT/install.sh"
  run "$REPO_ROOT/install.sh"
  [ "$status" -eq 0 ]
}

@test "install.sh falls back to forwarding shims when symlinks are unavailable" {
  SEMANTIC_GIT_NO_SYMLINKS=1 run "$REPO_ROOT/install.sh"
  [ "$status" -eq 0 ]
  [ -x "$PREFIX/bin/git-feat" ]
  [ ! -L "$PREFIX/bin/git-feat" ]

  setup_repo
  export PATH="$PREFIX/bin:/usr/bin:/bin:/usr/local/bin:/opt/homebrew/bin"
  run git feat --dry-run
  [ "$status" -eq 0 ]
  [ "$output" = "feat: add feat" ]

  run "$REPO_ROOT/install.sh" --uninstall
  [ ! -e "$PREFIX/bin/git-feat" ]
}
