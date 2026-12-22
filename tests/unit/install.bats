#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  export PREFIX="$BATS_TEST_TMPDIR/prefix"
}

@test "install.sh installs only git-semantic, and its generated commands use that install" {
  run "$REPO_ROOT/install.sh"
  [ "$status" -eq 0 ]
  [ -x "$PREFIX/bin/git-semantic" ]
  [ "$(ls "$PREFIX/bin" | tr '\n' ' ')" = "git-semantic " ]

  setup_repo
  export PATH="$PREFIX/bin:$(path_without_repo_bin)"
  run git semantic commit feat --dry-run
  [ "$status" -eq 0 ]
  [ "$output" = "feat: add feat" ]

  # setup generates the git <type> commands from the installed copy
  run git semantic setup
  [ "$status" -eq 0 ]
  # (compare the tail only: Windows spells the same prefix /tmp/... and C:/...)
  grep -q "share/semantic-git/bin/git-semantic" .git/semantic-git/bin/git-feat
  if grep -q "$REPO_ROOT/bin/git-semantic" .git/semantic-git/bin/git-feat; then false; fi
  run git feat --dry-run
  [ "$output" = "feat: add feat" ]
}

@test "install.sh --uninstall removes everything it installed" {
  "$REPO_ROOT/install.sh"
  run "$REPO_ROOT/install.sh" --uninstall
  [ "$status" -eq 0 ]
  [ ! -e "$PREFIX/bin/git-semantic" ]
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
  [ -x "$PREFIX/bin/git-semantic" ]
  [ ! -L "$PREFIX/bin/git-semantic" ]

  setup_repo
  export PATH="$PREFIX/bin:$(path_without_repo_bin)"
  run git semantic commit feat --dry-run
  [ "$status" -eq 0 ]
  [ "$output" = "feat: add feat" ]

  run "$REPO_ROOT/install.sh" --uninstall
  [ ! -e "$PREFIX/bin/git-semantic" ]
}
