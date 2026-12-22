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
    [[ "$output" == *"Invalid commit message"* ]]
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
  write_config '[commit]' '  type = feat' '  type = hotfix'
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
  [[ "$output" == *"Missing ticket"* ]]
  echo "feat(other): wrong scope" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  echo "feat(ABC-12): ok" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
}

# --- check-branch ---------------------------------------------------------------

@test "check-branch accepts exempt and ticket branches" {
  for b in main master develop ABC-1/some-thing XY-99_other-thing; do
    run git semantic check-branch "$b"
    [ "$status" -eq 0 ]
  done
}

@test "check-branch rejects other names" {
  for b in my-feature feature/ABC-1 ABC-1/Bad_Case abc-1/lower; do
    run git semantic check-branch "$b"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Invalid branch name"* ]]
  done
}

@test "check-branch defaults to the current branch" {
  checkout oops
  run git semantic check-branch
  [ "$status" -eq 1 ]
  checkout ABC-1/fine
  run git semantic check-branch
  [ "$status" -eq 0 ]
}

@test "branch.pattern and branch.exempt are configurable" {
  write_config '[branch]' '  exempt = trunk' '  pattern = ^(feature|bugfix)/[a-z0-9-]+$'
  run git semantic check-branch trunk
  [ "$status" -eq 0 ]
  run git semantic check-branch feature/new-thing
  [ "$status" -eq 0 ]
  run git semantic check-branch ABC-1/thing
  [ "$status" -eq 1 ]
}

# --- check <range> --------------------------------------------------------------

@test "check passes when every commit in the range conforms" {
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "fix(A-1): two"
  run git semantic check HEAD~2..HEAD
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 commit(s)"* ]]
}

@test "check fails and names the offending commit" {
  git commit -q --allow-empty -m "feat: one"
  git commit -q --allow-empty -m "oops not semantic"
  run git semantic check HEAD~2..HEAD
  [ "$status" -eq 1 ]
  [[ "$output" == *"oops not semantic"* ]]
  [[ "$output" == *"1 of 2"* ]]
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
  [[ "$output" == *"Invalid commit message"* ]]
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
  [[ "$output" == *"ticket.required"* ]]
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

@test "init creates a config that git can parse and which reproduces defaults" {
  run git semantic init
  [ "$status" -eq 0 ]
  git config --file .semantic-git --get ticket.pattern
  run git semantic config
  [[ "$output" == *"feat fix chore test refactor docs style perf build ci"* ]]
  [[ "$output" == *"branch.exempt:   main master develop"* ]]
  run git semantic init
  [ "$status" -eq 1 ]
}

@test "config works without a .semantic-git file" {
  run git semantic config
  [ "$status" -eq 0 ]
  [[ "$output" == *"<none, using defaults>"* ]]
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
  [[ "$output" == *"Usage: git semantic"* ]]
  run git semantic --version
  [[ "$output" == semantic-git\ * ]]
}
