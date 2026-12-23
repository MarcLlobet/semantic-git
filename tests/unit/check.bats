#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() { setup_repo; }

write_config() { printf '%s\n' "$@" >.semantic-git; }

# --- check-message --------------------------------------------------------------

@test "check-message accepts conventional subjects" {
  for msg in "feat: add thing" "fix(ABC-1): handle it" "chore(scope)!: breaking" "ci: tweak"; do
    echo "$msg" >msg
    run git semantic check-message msg
    [ "$status" -eq 0 ]
  done
}

@test "check-message rejects bad subjects with a helpful message" {
  for msg in "add thing" "Feat: caps" "feat:no space" "wip: nope" "feat: "; do
    echo "$msg" >msg
    run git semantic check-message msg
    [ "$status" -eq 1 ]
    [[ "$output" == *"Invalid commit message"* ]] || false
  done
}

@test "check-message ignores comment lines and leading blanks" {
  printf '\n# a comment\nfix: real subject\n\nbody\n' >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
}

@test "check-message skips merge, revert and fixup commits" {
  for msg in "Merge branch 'x'" 'Revert "feat: x"' "fixup! feat: x" "squash! feat: x"; do
    echo "$msg" >msg
    run git semantic check-message msg
    [ "$status" -eq 0 ]
  done
}

@test "check-message honours custom commit.type list" {
  write_config '[types]' 'feat' 'hotfix  Urgent production fix'
  echo "hotfix: urgent" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "docs: nope" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "ticket.required demands a ticket scope" {
  write_config '[types]' 'feat' '[ticket]' '  required = true'
  echo "feat: no ticket" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  [[ "$output" == *"Missing ticket"* ]] || false
  echo "feat(other): wrong scope" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  echo "feat(ABC-12): ok" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
}

# --- [skip]: tools that write their own messages ---------------------------------

@test "[skip] prefixes pass every check, even when a ticket is required" {
  write_config '[ticket]' 'required = true' '[skip]' 'dependabot' 'Bump' 'Update dependency' 'chore(deps)'
  for msg in "dependabot: bump x" "Bump lodash from 1 to 2" "Update dependency foo to v2" "chore(deps): update bar"; do
    echo "$msg" >msg
    run git semantic check-message msg
    [ "$status" -eq 0 ]
  done
  for msg in "feat: no ticket" "random message" "chore(deps-dev): not skipped"; do
    echo "$msg" >msg
    run git semantic check-message msg
    [ "$status" -eq 1 ]
  done
}

@test "a [skip] prefix is literal text, not a pattern" {
  write_config '[skip]' 'chore(deps)'
  echo "chore(deps): bump x" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "choreXdepsX: bump x" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "init skips dependabot commits, by author" {
  rm .semantic-git
  git semantic init
  git commit -q --no-verify --allow-empty --author='dependabot[bot] <bot@example.com>' -m "Bump lodash from 1 to 2"
  run git semantic check
  [ "$status" -eq 0 ]
  # the same message from a person is checked
  git commit -q --no-verify --allow-empty -m "Bump lodash from 1 to 2"
  run git semantic check
  [ "$status" -eq 1 ]
}

@test "a dependabot pull request title is skipped through SEMANTIC_GIT_AUTHOR" {
  echo "Bump lodash from 1 to 2" >msg
  SEMANTIC_GIT_AUTHOR='dependabot[bot]' run git semantic check-message msg
  [ "$status" -eq 0 ]
  SEMANTIC_GIT_AUTHOR='someone' run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "no [skip], or an empty one, skips nobody and is not an error" {
  for config in '[types]' '[skip]'; do
    write_config '[types]' 'feat' "$config" '# dependabot'
    git commit -q --allow-empty --author='dependabot[bot] <bot@example.com>' -m "Bump lodash from 1 to 2"
    run git semantic check
    [ "$status" -eq 1 ]
    git commit -q --allow-empty -m "feat: fine"
    run git semantic check
    [ "$status" -eq 0 ]
    run git semantic config
    [ "$status" -eq 0 ]
  done
}

@test "skipped commits count as conforming in a range check" {
  write_config '[types]' 'fix' '[skip]' 'Bump'
  git commit -q --allow-empty -m "Bump lodash from 1 to 2"
  git commit -q --allow-empty -m "fix: real change"
  run git semantic check HEAD~2..HEAD
  [ "$status" -eq 0 ]
}

@test "branch names are not checked at all" {
  run git semantic check-branch main
  [ "$status" -eq 2 ]
}

# --- check <range> --------------------------------------------------------------

@test "check passes when every commit in the range conforms" {
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "fix(A-1): two"
  run git semantic check HEAD~2..HEAD
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 commit(s)"* ]] || false
}

@test "check fails and names the offending commit" {
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "oops not semantic"
  run git semantic check HEAD~2..HEAD
  [ "$status" -eq 1 ]
  [[ "$output" == *"oops not semantic"* ]] || false
  [[ "$output" == *"1 of 2"* ]] || false
}

@test "check without a range and without upstream checks the last commit" {
  git commit -q --allow-empty -m "bad"
  run git semantic check
  [ "$status" -eq 1 ]
  git commit -q --allow-empty -m "fix: good"
  run git semantic check
  [ "$status" -eq 0 ]
}

# --- hooks ----------------------------------------------------------------------

@test "hooks install blocks non-conforming commits and allows good ones" {
  run git semantic hooks install
  [ "$status" -eq 0 ]
  run git commit --allow-empty -m "not conventional"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Invalid commit message"* ]] || false
  run git commit --allow-empty -m "feat: conventional"
  [ "$status" -eq 0 ]
}

@test "hook is bypassable with --no-verify" {
  git semantic hooks install
  run git commit --no-verify --allow-empty -m "whatever"
  [ "$status" -eq 0 ]
}

@test "hook lets git <type> commits through" {
  git semantic hooks install
  checkout ABC-9/some-work
  run git feat --allow-empty
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "feat(ABC-9): some work" ]
}

@test "hooks install refuses to overwrite a foreign hook without --force" {
  mkdir -p .git/hooks
  printf '#!/bin/sh\nexit 0\n' >.git/hooks/commit-msg
  run git semantic hooks install
  [ "$status" -eq 1 ]
  run git semantic hooks install --force
  [ "$status" -eq 0 ]
}

@test "hooks status and uninstall" {
  run git semantic hooks status
  [ "$status" -eq 1 ]
  git semantic hooks install
  run git semantic hooks status
  [ "$status" -eq 0 ]
  git semantic hooks uninstall
  [ ! -e .git/hooks/commit-msg ]
}

@test "uninstall leaves foreign hooks alone" {
  mkdir -p .git/hooks
  printf '#!/bin/sh\nexit 0\n' >.git/hooks/commit-msg
  run git semantic hooks uninstall
  [ -e .git/hooks/commit-msg ]
}

# --- git <type> + config --------------------------------------------------------

@test "git <type> fails on a non-ticket branch when ticket.required" {
  write_config '[types]' 'feat' '[ticket]' '  required = true'
  run git feat --allow-empty
  [ "$status" -eq 1 ]
  [[ "$output" == *"ticket.required"* ]] || false
  checkout ABC-1/ok
  run git feat --allow-empty
  [ "$status" -eq 0 ]
}

# --- init / config / misc -------------------------------------------------------

@test "init copies the shipped default.semantic-git.json, byte for byte" {
  rm .semantic-git
  run git semantic init
  [ "$status" -eq 0 ]
  cmp .semantic-git.json "$REPO_ROOT/config/default.semantic-git.json"
}

@test "init keeps an existing .semantic-git.json, and can run again" {
  printf '{"types":{"feed":{}}}\n' >.semantic-git.json
  run git semantic init
  [ "$status" -eq 0 ]
  [[ "$output" == *"kept .semantic-git.json"* ]] || false
  [ "$(cat .semantic-git.json)" = '{"types":{"feed":{}}}' ]
  run git semantic init
  [ "$status" -eq 0 ]
}

@test "init prepares the clone: hook and commands, in one step" {
  rm .semantic-git
  rm -rf .git/semantic-git .git/hooks/commit-msg
  git config --local --remove-section alias 2>/dev/null || true
  run git semantic init
  [ "$status" -eq 0 ]
  [ -x .git/hooks/commit-msg ]
  run git feat --dry-run "add login"
  [ "$output" = "feat: add login" ]
}

@test "init adds setup to the prepare script of an npm project" {
  printf '{\n    "name": "app",\n    "scripts": {\n        "test": "x"\n    }\n}\n' >package.json
  run git semantic init
  [ "$status" -eq 0 ]
  [[ "$output" == *'added "git semantic setup" to the prepare script'* ]] || false
  [ "$(node -p 'require("./package.json").scripts.prepare')" = "git semantic setup" ]
  [ "$(node -p 'require("./package.json").scripts.test')" = "x" ]
  grep -q '^        "prepare"' package.json # keeps the 4-space indentation
  run git semantic init
  [[ "$output" == *"kept the prepare script"* ]] || false
  [ "$(grep -c 'git semantic setup' package.json)" -eq 1 ]
}

@test "init keeps the steps of an existing prepare script" {
  printf '{"scripts":{"prepare":"husky"}}\n' >package.json
  git semantic init
  [ "$(node -p 'require("./package.json").scripts.prepare')" = "husky && git semantic setup" ]
}

@test "init outside an npm project creates no package.json" {
  git semantic init
  [ ! -e package.json ]
}

@test "after setup, git semantic works without git-semantic on PATH" {
  PATH="/usr/bin:/bin" run git semantic types
  [ "$status" -eq 0 ]
  [[ "$output" == *"feat"* ]] || false
  git config --local --get alias.semantic | grep -q semantic-git-alias
}

@test "a type named semantic gets no command, and alias.semantic stays" {
  write_config '[types]' 'feat' 'semantic'
  run git semantic sync
  [[ "$output" == *'skipped "semantic"'* ]] || false
  git config --local --get alias.semantic | grep -q 'bin/git-semantic"'
}

@test "init allows feat and fix, with their releases" {
  rm .semantic-git
  git semantic init
  run git semantic config
  echo "$output" | grep -q '^types: *feat fix$'
  echo "$output" | grep -q '^skip: *dependabot$'
  [ "$(jq -r '.types.feat.release' .semantic-git.json)" = minor ]
  [ "$(jq -r '.types.fix.release' .semantic-git.json)" = patch ]
  run git semantic sync
  [ "$(ls .git/semantic-git/bin | tr '\n' ' ')" = "git-feat git-fix " ]
}

@test "without .semantic-git there are no types: no commands, and no commit passes" {
  rm .semantic-git
  run git semantic sync
  [ "$status" -eq 0 ]
  [[ "$output" == *"no types in .semantic-git"* ]] || false
  [ -z "$(ls .git/semantic-git/bin)" ]
  echo "feat: anything" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  [[ "$output" == *"No commit types are allowed yet"* ]] || false
}

@test "an empty [types] is no types, not the shipped list" {
  for content in '' '[types]' '[types]\n# feat  commented out\n' '[skip]\nrenovate\n'; do
    printf "$content" >.semantic-git
    run git semantic sync
    [ "$status" -eq 0 ]
    [ -z "$(ls .git/semantic-git/bin)" ]
    [ -z "$(git config --local --get-regexp '^alias\.' | grep -v '^alias\.semantic ' || true)" ]
    for msg in "feat: x" "fix(ABC-1): x" ": x" "x"; do
      echo "$msg" >msg
      run git semantic check-message msg
      [ "$status" -eq 1 ]
    done
    run git semantic types
    [ "$status" -eq 0 ]
    [[ "$output" == *"No types in .semantic-git.json yet"* ]] || false
    run git semantic commit feat --allow-empty "x"
    [ "$status" -eq 2 ]
    [[ "$output" == *"allowed: (none)"* ]] || false
  done
}

@test "git messages and skipped bots still pass with no types" {
  printf '[types]\n[skip]\nrenovate\n' >.semantic-git
  for msg in "Merge branch 'x'" "renovate: bump"; do
    echo "$msg" >msg
    run git semantic check-message msg
    [ "$status" -eq 0 ]
  done
}

@test "a section the repo leaves out is empty, never the shipped one" {
  write_config '[ticket]' 'required = true'
  run git semantic config
  [[ "$output" == *"ticket.required: true"* ]] || false
  echo "$output" | grep -q '^types: *(none)$'
  echo "$output" | grep -q '^skip: *$'
}

@test "setup without a config says that nothing is allowed, and how to start" {
  rm .semantic-git
  run git semantic setup
  [ "$status" -eq 0 ]
  [[ "$output" == *"no .semantic-git.json here, so no commit types are allowed"* ]] || false
  [[ "$output" == *"git semantic init"* ]] || false
}

@test "config works without a .semantic-git file" {
  rm .semantic-git
  run git semantic config
  [ "$status" -eq 0 ]
  [[ "$output" == *"config file:     <none>"* ]] || false
  [[ "$output" == *"types:           (none)"* ]] || false
}

@test "unknown command and no repo are reported" {
  run git semantic nope
  [ "$status" -eq 2 ]
  cd "$BATS_TEST_TMPDIR" && mkdir -p norepo && cd norepo
  run git semantic check
  [ "$status" -eq 128 ]
}

@test "git semantic -h and --version work" {
  run git semantic -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage: git semantic"* ]] || false
  run git semantic --version
  [[ "$output" == semantic-git\ * ]] || false
}

# --- custom types: types, commit, sync, setup ------------------------------------

@test "a type listed in [types] is accepted by the checks" {
  write_config '[types]' 'feat' 'feed  Changes to the content feed'
  echo "feed: add rss" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "other: nope" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  [[ "$output" == *"feed"* ]] || false
}

@test "[types] is exactly what is allowed" {
  write_config '[types]' 'feat'
  run git semantic types
  [ "$(echo "$output" | tr -d ' ')" = "feat" ]
  write_config '[types]' 'fix' 'feed  Changes to the content feed'
  run git semantic types
  [[ "$output" != *"feat"* ]] || false
  [[ "$output" == *"fix "* ]] || false
  [[ "$output" == *"feed"*"Changes to the content feed"* ]] || false
  echo "feat: no longer allowed" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "the error's example uses a type you allow" {
  write_config '[types]' 'feed' 'feat'
  echo "nope" >msg
  run git semantic check-message msg
  [[ "$output" == *"example:  feed(ABC-123): handle empty cart"* ]] || false
}

@test "a single type gives a single command" {
  write_config '[types]' 'feat'
  run git semantic sync
  [ "$(ls .git/semantic-git/bin | tr '\n' ' ')" = "git-feat " ]
  run git feat --dry-run "add login"
  [ "$output" = "feat: add login" ]
  run git fix --dry-run
  [ "$status" -ne 0 ]
}

@test "types shows the descriptions of .semantic-git" {
  run git semantic types
  [ "$status" -eq 0 ]
  [[ "$output" == *"feat "*"A new feature"* ]] || false
  [[ "$output" == *"docs "*"Documentation only"* ]] || false
}

@test "invalid custom type names are ignored with a warning" {
  write_config '[types]' 'feat' 'Bad-Name  nope'
  run git semantic types
  [[ "$output" == *'ignoring type "Bad-Name"'* ]] || false
  echo "Bad-Name: x" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "git semantic commit makes a commit with any allowed type" {
  write_config '[types]' 'feat' 'feed  x'
  run git semantic commit feed --allow-empty "add rss"
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "feed: add rss" ]
}

@test "git semantic commit rejects unknown types and lists the allowed ones" {
  run git semantic commit nope --allow-empty "x"
  [ "$status" -eq 2 ]
  [[ "$output" == *"Unknown type"* ]] || false
  [[ "$output" == *"feat fix"* ]] || false
}

@test "sync adds a git <type> command for custom types, and it commits" {
  write_config '[types]' 'feat' 'feed  Changes to the content feed'
  run git semantic sync
  [ "$status" -eq 0 ]
  [[ "$output" == *"+ added: git feed"* ]] || false
  checkout ABC-5/feed-things
  run git feed --allow-empty
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "feed(ABC-5): feed things" ]
  run git feed -h
  [[ "$output" == *"Changes to the content feed"* ]] || false
}

@test "sync generates exactly the listed types, and nothing else" {
  write_config '[types]' 'feat' 'fix' 'chore'
  run git semantic sync
  [ "$status" -eq 0 ]
  # the other seven defaults lose their command
  [[ "$output" == *"- removed: git perf"* ]] || false
  [[ "$output" == *"- removed: git ci"* ]] || false
  [ "$(ls .git/semantic-git/bin | tr '\n' ' ')" = "git-chore git-feat git-fix " ]
  run git chore --allow-empty
  [ "$status" -eq 0 ]
  [ "$(last_message)" = "chore: add chore" ]
  run git perf --dry-run
  [ "$status" -ne 0 ]
  [[ "$output" == *"not a git command"* ]] || false
}

@test "listing a type that was not there adds exactly that command" {
  write_config '[types]' 'feat' 'fix' 'chore' 'feed  Changes to the content feed'
  run git semantic sync
  [[ "$output" == *"+ added: git feed"* ]] || false
  [ "$(ls .git/semantic-git/bin | tr '\n' ' ')" = "git-chore git-feat git-feed git-fix " ]
}

@test "sync is idempotent" {
  write_config '[types]' 'feat' 'feed  x'
  git semantic sync
  run git semantic sync
  [ "$status" -eq 0 ]
  [[ "$output" != *"added"* ]] || false
  [[ "$output" != *"removed"* ]] || false
}

@test "the generated commands live in .git, so nothing can be committed by accident" {
  write_config '[types]' 'feed  x'
  git semantic sync
  [ -x .git/semantic-git/bin/git-feed ]
  git add -A
  run git status --short
  [[ "$output" != *"semantic-git/bin"* ]] || false
}

@test "generated commands and the hook work with an empty PATH setup (paths are baked in)" {
  write_config '[types]' 'feed  x'
  git semantic setup
  git_bin="$(command -v git)"
  PATH="$(dirname "$git_bin"):/usr/bin:/bin"
  run git commit --allow-empty -m "random"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Invalid commit message"* ]] || false
  run git feed --allow-empty "ok"
  [ "$status" -eq 0 ]
}

@test "sync removes commands of types that were dropped, and keeps foreign aliases" {
  git config --local alias.mine '!echo mine'
  write_config '[types]' 'feat' 'feed  x'
  git semantic sync
  [ -n "$(git config --local --get alias.feed)" ]
  write_config '[types]' 'feat' 'other  x'
  run git semantic sync
  [[ "$output" == *"- removed: git feed"* ]] || false
  [ -z "$(git config --local --get alias.feed || true)" ]
  [ -n "$(git config --local --get alias.other)" ]
  [ "$(git config --local --get alias.mine)" = "!echo mine" ]
}

@test "sync never overwrites an alias you wrote yourself" {
  git config --local alias.feed '!echo mine'
  write_config '[types]' 'feat' 'feed  x'
  run git semantic sync
  [[ "$output" == *"you already have an alias.feed"* ]] || false
  [ "$(git config --local --get alias.feed)" = "!echo mine" ]
}

@test "sync skips types that collide with git's own commands" {
  write_config '[types]' 'feat' 'merge  x'
  run git semantic sync
  [[ "$output" == *"git already has a 'merge' command"* ]] || false
  [ -z "$(git config --local --get alias.merge || true)" ]
  # the generic command still works
  run git semantic commit merge --dry-run "x"
  [ "$output" = "merge: x" ]
}

@test "setup installs the hook and the commands in one go" {
  write_config '[types]' 'feat' 'feed  x'
  run git semantic setup
  [ "$status" -eq 0 ]
  [ -x .git/hooks/commit-msg ]
  [ -n "$(git config --local --get alias.feed)" ]
  run git commit --allow-empty -m "not conventional"
  [ "$status" -ne 0 ]
  run git commit --allow-empty -m "feed: allowed by the hook too"
  [ "$status" -eq 0 ]
}

@test "the shipped config has no pattern, and describes every type" {
  rm .semantic-git
  git semantic init
  run grep -iE 'pattern|regex|\^' .semantic-git.json
  [ "$status" -eq 1 ]
  while IFS= read -r line; do
    [[ "$line" =~ ^[a-z]+\ +[A-Z] ]] || false
  done <<<"$(git semantic types)"
}

# --- the .semantic-git file format ------------------------------------------------

@test "comments, blank lines, tabs, CRLF and section case are all fine" {
  printf '# top comment\r\n\r\n[Types]   # trailing comment\r\n\tfeat\t\tA new feature  # why\r\n  # a comment line\r\n\thotfix\r\n[SKIP]\r\nBump\r\n' >.semantic-git
  run git semantic types
  [[ "$output" == *"feat "*"A new feature"* ]] || false
  [[ "$output" != *"why"* ]] || false
  [[ "$output" == *"hotfix"* ]] || false
  echo "hotfix: x" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "Bump x from 1 to 2" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "Other x" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "required accepts yes/on/1/true and rejects the rest" {
  for v in true yes on 1; do
    write_config '[types]' 'feat' '[ticket]' "required = $v"
    run git feat --allow-empty
    [ "$status" -eq 1 ]
  done
  for v in false no off 0; do
    write_config '[types]' 'feat' '[ticket]' "required = $v"
    run git feat --allow-empty
    [ "$status" -eq 0 ]
  done
}

@test "init angular writes the 11 types of the Angular convention" {
  rm -f .semantic-git .semantic-git.json
  run git semantic init angular
  [ "$status" -eq 0 ]
  [[ "$output" == *"11 types of the Angular convention"* ]] || false
  cmp "$REPO_ROOT/config/angular.semantic-git.json" .semantic-git.json
  [ "$(jq -r '.types | keys_unsorted | join(" ")' .semantic-git.json)" = "feat fix perf refactor docs style test build ci chore revert" ]
  node "$REPO_ROOT/tests/validate-config.js" .semantic-git.json
}

@test "init with an unknown starter says which ones exist" {
  rm -f .semantic-git .semantic-git.json
  run git semantic init nope
  [ "$status" -eq 2 ]
  [[ "$output" == *"use angular"* ]] || false
  [ ! -e .semantic-git.json ]
}

@test "git semantic <type> commits like git <type>, even without setup" {
  rm -rf .git/semantic-git
  git config --local --remove-section alias 2>/dev/null || true
  run git semantic feat --dry-run "add login"
  [ "$status" -eq 0 ]
  [ "$output" = "feat: add login" ]
  run git semantic nope --dry-run x
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown command 'nope'"* ]] || false
}

@test "a type that clashes with git is skipped, and setup says which command to use" {
  write_config '[types]' 'feat' 'merge' 'check'
  run git semantic sync
  [[ "$output" == *'skipped "merge"'*"use: git semantic merge"* ]] || false
  run git semantic merge --dry-run "x"
  [ "$output" = "merge: x" ]
  # named like a git semantic command: it stays a command, commit <type> works
  run git semantic commit check --dry-run "x"
  [ "$output" = "check: x" ]
}
