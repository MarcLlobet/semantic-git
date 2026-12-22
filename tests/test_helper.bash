# Shared helpers: every test runs inside a throwaway git repository.

REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"

setup_repo() {
  export HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$HOME"
  export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
  export GIT_CONFIG_NOSYSTEM=1
  git config --global user.name "Test"
  git config --global user.email "test@example.com"
  git config --global init.defaultBranch main
  git config --global commit.gpgsign false

  export PATH="$REPO_ROOT/bin:$PATH"
  WORK="$BATS_TEST_TMPDIR/work"
  mkdir -p "$WORK"
  cd "$WORK"
  git init -q
  git commit -q --allow-empty -m "initial"
}

checkout() { git checkout -q -B "$1"; }

last_message() { git log -1 --format=%s; }
