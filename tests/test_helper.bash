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
  # There are no default types: each test repo lists its own, here the ten of the
  # fixture. The git <type> commands are generated from them, like `prepare` does.
  cp "$REPO_ROOT/tests/fixture.semantic-git" .semantic-git
  git add .semantic-git
  git commit -q -m "initial"
  git semantic sync >/dev/null
}

checkout() { git checkout -q -B "$1"; }

last_message() { git log -1 --format=%s; }

# PATH minus the given directories. Built with a loop, because quoted patterns
# in ${PATH//"..."/} keep their quotes in bash 3.2 (the macOS default).
path_without() {
  local IFS=: out="" entry dir skip
  for entry in $PATH; do
    skip=0
    for dir in "$@"; do [ "$entry" = "$dir" ] && skip=1; done
    [ "$skip" -eq 1 ] || out="${out:+$out:}$entry"
  done
  printf '%s' "$out"
}

# PATH with the repo's own bin/ removed, so tests only see what was installed.
path_without_repo_bin() { path_without "$REPO_ROOT/bin"; }
