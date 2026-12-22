#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

# A fake `gh` that answers the three calls add-previews.sh makes.
setup() {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  cat >"$BATS_TEST_TMPDIR/bin/gh" <<'GH'
#!/usr/bin/env bash
case "$1 $2" in
  "pr list") printf '7 feat/seven\n9 fix/nine\n12 docs/twelve\n' ;;
  "run list")
    case "$*" in
      *feat/seven*) echo 111 ;;
      *fix/nine*) echo 222 ;;
      *) : ;; # docs/twelve has no successful preview build yet
    esac ;;
  "run download")
    dir=""; name=""
    while [ $# -gt 0 ]; do case "$1" in --dir) dir="$2"; shift ;; --name) name="$2"; shift ;; esac; shift; done
    [ "$name" = "site-preview" ] || exit 1
    # run 222's artifact has expired
    case "$FAKE_GH_EXPIRED" in *"$dir"*) exit 1 ;; esac
    mkdir -p "$dir" && echo preview >"$dir/index.html" ;;
esac
GH
  chmod +x "$BATS_TEST_TMPDIR/bin/gh"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  SITE="$BATS_TEST_TMPDIR/site"
  mkdir -p "$SITE"
}

@test "adds a preview folder for each open PR that has a build" {
  FAKE_GH_EXPIRED="" run "$REPO_ROOT/scripts/add-previews.sh" "$SITE"
  [ "$status" -eq 0 ]
  [ -f "$SITE/PR-7/index.html" ]
  [ -f "$SITE/PR-9/index.html" ]
  [ ! -e "$SITE/PR-12" ]
  [[ "$output" == *"PR #12: no preview build yet"* ]] || false
}

@test "an expired artifact is skipped without failing the deploy" {
  FAKE_GH_EXPIRED="$SITE/PR-9" run "$REPO_ROOT/scripts/add-previews.sh" "$SITE"
  [ "$status" -eq 0 ]
  [ -f "$SITE/PR-7/index.html" ]
  [ ! -e "$SITE/PR-9" ]
  [[ "$output" == *"PR #9: preview expired"* ]] || false
}

@test "requires a site directory" {
  run "$REPO_ROOT/scripts/add-previews.sh"
  [ "$status" -ne 0 ]
}
