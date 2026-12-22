#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

types() { for f in "$REPO_ROOT"/bin/git-*; do t="${f##*/git-}"; [ "$t" = semantic ] || echo "$t"; done; }

@test "every git-<type> wrapper is identical to git-feat except for its type" {
  expected="$(sed 's/semantic_git_main feat /semantic_git_main TYPE /' "$REPO_ROOT/bin/git-feat")"
  for t in $(types); do
    actual="$(sed "s/semantic_git_main $t /semantic_git_main TYPE /" "$REPO_ROOT/bin/git-$t")"
    [ "$actual" = "$expected" ] || {
      echo "bin/git-$t differs from bin/git-feat (beyond the type)" >&2
      return 1
    }
    # and it really passes its own type
    grep -q "^semantic_git_main $t \"\$@\"\$" "$REPO_ROOT/bin/git-$t"
  done
}

@test "wrappers are executable" {
  for f in "$REPO_ROOT"/bin/git-*; do [ -x "$f" ]; done
}

@test "package.json bin lists exactly the files in bin/" {
  run node -e '
    const fs = require("fs"), path = require("path");
    const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
    const listed = Object.entries(pkg.bin).map(([name, file]) => {
      if (path.basename(file) !== name) throw new Error(name + " -> " + file);
      return name;
    }).sort();
    const files = fs.readdirSync("bin").sort();
    if (JSON.stringify(listed) !== JSON.stringify(files)) {
      throw new Error("bin mismatch:\n" + listed + "\n" + files);
    }
  '
  [ "$status" -eq 0 ]
}

@test "the package has zero runtime dependencies" {
  run node -p 'const p = require("./package.json"); Object.keys({...p.dependencies, ...p.peerDependencies, ...p.optionalDependencies}).length'
  [ "$status" -eq 0 ]
  [ "$output" = "0" ]
}
