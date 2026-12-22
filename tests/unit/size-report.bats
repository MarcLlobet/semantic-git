#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

mkpkg() { # mkpkg <dir> <payload-bytes> [<extra package.json fields>]
  mkdir -p "$1/lib"
  head -c "$2" /dev/zero | tr '\0' 'a' >"$1/lib/data.txt"
  printf '{"name":"demo","version":"1.0.0","files":["lib"]%s}\n' "${3:-}" >"$1/package.json"
}

@test "reports the package size for one directory" {
  mkpkg "$BATS_TEST_TMPDIR/head" 5000
  run "$REPO_ROOT/scripts/size-report.sh" "$BATS_TEST_TMPDIR/head"
  [ "$status" -eq 0 ]
  [[ "$output" == *"<!-- semantic-git-size -->"* ]] || false
  [[ "$output" == *"Unpacked"* ]] || false
  [[ "$output" == *"| Runtime dependencies | 0 |"* ]] || false
}

@test "compares against a base and shows the change" {
  mkpkg "$BATS_TEST_TMPDIR/base" 1000
  mkpkg "$BATS_TEST_TMPDIR/head" 51000
  run "$REPO_ROOT/scripts/size-report.sh" "$BATS_TEST_TMPDIR/head" "$BATS_TEST_TMPDIR/base"
  [ "$status" -eq 0 ]
  [[ "$output" == *"| This PR | Base | Change |"* ]] || false
  [[ "$output" == *"+50.0 kB"* ]] || false
}

@test "warns when runtime dependencies are added" {
  mkpkg "$BATS_TEST_TMPDIR/base" 100
  mkpkg "$BATS_TEST_TMPDIR/head" 100 ',"dependencies":{"left-pad":"1.0.0"}'
  run "$REPO_ROOT/scripts/size-report.sh" "$BATS_TEST_TMPDIR/head" "$BATS_TEST_TMPDIR/base"
  [[ "$output" == *"| Runtime dependencies | 1 | 0 | +1 |"* ]] || false
  [[ "$output" == *"adds runtime dependencies"* ]] || false
}

@test "reports the real package of this repository" {
  run "$REPO_ROOT/scripts/size-report.sh" "$REPO_ROOT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Files in the package"* ]] || false
}

@test "a base without a package falls back to the head-only report" {
  mkpkg "$BATS_TEST_TMPDIR/head" 100
  mkdir -p "$BATS_TEST_TMPDIR/empty-base"
  run "$REPO_ROOT/scripts/size-report.sh" "$BATS_TEST_TMPDIR/head" "$BATS_TEST_TMPDIR/empty-base"
  [ "$status" -eq 0 ]
  [[ "$output" == *"| Packed (tarball)"* ]] || false
  [[ "$output" == *"no package to compare with"* ]] || false
  [[ "$output" != *"Base"* ]] || false
}
