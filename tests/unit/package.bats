#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

@test "only git-semantic ships: the git <type> commands are generated, not listed" {
  [ "$(ls "$REPO_ROOT/bin")" = "git-semantic" ]
  [ -x "$REPO_ROOT/bin/git-semantic" ]
  run node -p 'Object.keys(require("./package.json").bin).join(",")'
  [ "$output" = "git-semantic" ]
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

@test "the shipped config exists, is part of the package and allows only feat and fix" {
  [ -f "$REPO_ROOT/config/default.semantic-git" ]
  run node -p 'require("./package.json").files.includes("config")'
  [ "$output" = "true" ]
  grep -q '^\[types\]' "$REPO_ROOT/config/default.semantic-git"
  [ "$(grep -cE '^[a-z]' "$REPO_ROOT/config/default.semantic-git")" -eq 3 ] # feat, fix, dependabot
  grep -q '^feat  ' "$REPO_ROOT/config/default.semantic-git"
  grep -q '^fix  ' "$REPO_ROOT/config/default.semantic-git"
}
