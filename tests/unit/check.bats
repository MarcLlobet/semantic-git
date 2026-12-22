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
  write_config '[ticket]' '  required = true'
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

@test "skipped commits count as conforming in a range check" {
  write_config '[skip]' 'Bump'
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
  write_config '[ticket]' '  required = true'
  run git feat --allow-empty
  [ "$status" -eq 1 ]
  [[ "$output" == *"ticket.required"* ]] || false
  checkout ABC-1/ok
  run git feat --allow-empty
  [ "$status" -eq 0 ]
}

@test "git <type> uses ticket.pattern from .semantic-git" {
  write_config '[ticket]' '  pattern = ^[0-9]+'
  checkout 77-fix-login
  run git fix --dry-run
  [ "$output" = "fix(77): fix login" ]
}

@test "env var overrides .semantic-git ticket pattern" {
  write_config '[ticket]' '  pattern = ^[0-9]+'
  checkout ABC-1/thing
  SEMANTIC_GIT_TICKET_PATTERN='^[A-Z]+-[0-9]+' run git fix --dry-run
  [ "$output" = "fix(ABC-1): thing" ]
}

# --- init / config / misc -------------------------------------------------------

@test "init copies the shipped default.semantic-git, byte for byte" {
  run git semantic init
  [ "$status" -eq 0 ]
  cmp .semantic-git "$REPO_ROOT/config/default.semantic-git"
  run git semantic init
  [ "$status" -eq 1 ]
}

@test "a repo without .semantic-git behaves exactly like one with the copied template" {
  run git semantic types
  without="$output"
  git semantic init
  run git semantic types
  [ "$output" = "$without" ]
  run git semantic config
  [[ "$output" == *"feat fix perf refactor docs style test build ci chore"* ]] || false
  # nothing is skipped until you list a tool
  echo "$output" | grep -q '^skip: *$'
}

@test "a section the repo leaves out falls back to the shipped config" {
  write_config '[ticket]' 'required = true'
  # [types] is not in this file: the shipped list applies
  run git semantic types
  [[ "$output" == *"feat "* ]] || false
  [[ "$output" == *"chore "* ]] || false
  # the ticket pattern comes from the shipped config, required from this file
  run git semantic config
  [[ "$output" == *"ticket.pattern:  ^[A-Z][A-Z0-9]*-[0-9]+"* ]] || false
  [[ "$output" == *"ticket.required: true"* ]] || false
}

@test "setup without a config tells you how to get one" {
  run git semantic setup
  [ "$status" -eq 0 ]
  [[ "$output" == *"no .semantic-git here"* ]] || false
  [[ "$output" == *"git semantic init"* ]] || false
}

@test "config works without a .semantic-git file" {
  run git semantic config
  [ "$status" -eq 0 ]
  [[ "$output" == *"<none: reading "*"config/default.semantic-git>"* ]] || false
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

@test "[types] is exactly what is allowed; without one, the shipped config applies" {
  run git semantic types
  [[ "$output" == *"feat "* ]] || false
  [[ "$output" == *"ci "* ]] || false
  write_config '[types]' 'fix' 'feed  Changes to the content feed'
  run git semantic types
  [[ "$output" != *"feat "* ]] || false
  [[ "$output" == *"fix "* ]] || false
  [[ "$output" == *"feed"*"Changes to the content feed"* ]] || false
  echo "feat: no longer allowed" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "types shows the built-in descriptions" {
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

@test "init ships the defaults on and many other types ready to uncomment" {
  git semantic init
  grep -q 'git semantic setup' .semantic-git
  # the commented examples are grouped
  grep -q '^# Keep a Changelog' .semantic-git
  grep -q '^# More types' .semantic-git
  grep -q '^# release: minor' .semantic-git
  # uncommenting one is all it takes to allow it
  run git semantic types
  [[ "$output" != *"security"* ]] || false
  sed -i.bak 's/^# security  /security  /' .semantic-git
  run git semantic types
  [[ "$output" == *"security"*"A security fix"* ]] || false
}

@test "every commented example in the template is a valid type once uncommented" {
  git semantic init
  # uncomment every "# name  description" example between [types] and [skip]
  sed -i.bak -E '/^\[types\]/,/^\[skip\]/ s/^# ([a-z][a-z0-9]*) {2,}([A-Za-z])/\1  \2/' .semantic-git
  run git semantic types
  [ "$status" -eq 0 ]
  [[ "$output" != *"ignoring type"* ]] || false
  for t in security hotfix revert wip i18n added changed deprecated removed fixed; do
    [[ "$output" == *"$t "* ]] || false
  done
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

@test "values are taken literally: regexes need no escaping" {
  write_config '[ticket]' 'pattern = ^[A-Z]+\.[0-9]+' 'required = no'
  checkout ABC.12/dotted
  run git semantic config
  [[ "$output" == *'ticket.pattern:  ^[A-Z]+\.[0-9]+'* ]] || false
  [[ "$output" == *"ticket.required: no"* ]] || false
  run git fix --dry-run
  [ "$output" = "fix(ABC.12): dotted" ]
}

@test "required accepts yes/on/1/true and rejects the rest" {
  for v in true yes on 1; do
    write_config '[ticket]' "required = $v"
    run git feat --allow-empty
    [ "$status" -eq 1 ]
  done
  for v in false no off 0; do
    write_config '[ticket]' "required = $v"
    run git feat --allow-empty
    [ "$status" -eq 0 ]
  done
}
