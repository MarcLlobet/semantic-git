# shellcheck shell=bash
# semantic-git checks, hooks and config helpers behind `git semantic`.
# Requires lib/semantic-git.sh to be sourced first. Compatible with bash 3.2+.

SEMANTIC_GIT_DEFAULT_TYPES="feat fix perf refactor docs style test build ci chore"
SEMANTIC_GIT_DEFAULT_SKIPS="main master develop"
SEMANTIC_GIT_HOOK_MARKER="# semantic-git-hook"

semantic_check_usage() {
  cat <<'USAGE'
Usage: git semantic <command> [options]

Commands:
  check [<range>]         Check commit subjects in a range (default: commits not
                          yet pushed, or the last commit when there is no upstream).
  check-message <file>    Check the message in <file> (used by the commit-msg hook).
  check-branch [<name>]   Check a branch name (default: the current branch).
  hooks install [--force] Install a commit-msg hook that runs check-message.
  hooks uninstall         Remove the hook installed by semantic-git.
  hooks status            Show whether the hook is installed.
  setup                   Install the hook and sync the commit commands (for "prepare").
  sync                    Create "git <type>" commands for your custom types.
  commit <type> [args]    Commit with any allowed type, e.g. git semantic commit feed.
  types                   List the allowed types and their descriptions.
  init                    Create a documented .semantic-git file in the repository.
  config                  Show the effective configuration.

Options:
  -h, --help              Show this help.
  --version               Show the semantic-git version.

Checks exit with status 1 when something does not conform, so they can be used
in CI. Configuration lives in .semantic-git.
USAGE
}

# The names listed in the [types] section. A type is one lowercase word: release
# tools parse the type that way.
semantic_git_declared_types() {
  semantic_git_section types | awk '{ print $1 }' | awk '!seen[$0]++'
}

semantic_warn_invalid_types() {
  local name
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    printf '! ignoring type "%s": use one lowercase word (letters and digits)\n' "$name" >&2
  done <<<"$(semantic_git_declared_types | grep -vE '^[a-z][a-z0-9]*$' || true)"
}

# Allowed types: exactly what [types] lists, or the ten defaults when it is empty.
semantic_git_types() {
  local declared
  declared="$(semantic_git_declared_types | grep -E '^[a-z][a-z0-9]*$' || true)"
  if [ -n "$declared" ]; then
    printf '%s\n' "$declared"
  else
    # shellcheck disable=SC2086 # a space-separated word list
    printf '%s\n' $SEMANTIC_GIT_DEFAULT_TYPES
  fi
}

# Branch patterns that are never checked: the [skip] section, or the defaults.
semantic_git_skips() {
  local lines
  lines="$(semantic_git_section skip)"
  if [ -n "$lines" ]; then
    printf '%s\n' "$lines"
  else
    # shellcheck disable=SC2086 # a space-separated word list
    printf '%s\n' $SEMANTIC_GIT_DEFAULT_SKIPS
  fi
}

semantic_check_fail() {
  printf '✖ %s\n' "$1" >&2
  shift
  local line
  for line in "$@"; do printf '  %s\n' "$line" >&2; done
  return 1
}

# semantic_check_subject <subject>: returns 0 if valid, otherwise prints why.
semantic_check_subject() {
  local subject="$1" types regex scope ticket_re matched

  case "$subject" in
    "Merge "* | "Revert "* | "fixup! "* | "squash! "* | "amend! "*) return 0 ;;
  esac

  types="$(semantic_git_types | paste -sd'|' -)"
  regex="^(${types})(\\(([^)]+)\\))?(!)?: (.+)\$"

  if ! [[ $subject =~ $regex ]]; then
    semantic_check_fail "Invalid commit message: \"$subject\"" \
      "expected: <type>(<scope>): <description>" \
      "types:    $(semantic_git_types | paste -sd' ' -)" \
      "example:  fix(ABC-123): handle empty cart"
    return 1
  fi

  if semantic_git_config_true ticket.required false; then
    scope="${BASH_REMATCH[3]}"
    ticket_re="$(semantic_git_ticket_pattern)"
    matched="$(printf '%s\n' "$scope" | grep -E -o "$ticket_re" | head -n 1 || true)"
    if [ -z "$scope" ] || [ "$matched" != "$scope" ]; then
      semantic_check_fail "Missing ticket in commit message: \"$subject\"" \
        "ticket.required is set: use <type>(<ticket>): <description>" \
        "example:  fix(ABC-123): handle empty cart"
      return 1
    fi
  fi
  return 0
}

semantic_check_message_file() {
  local file="${1:-}" subject
  if [ -z "$file" ] || [ ! -f "$file" ]; then
    echo "usage: git semantic check-message <file>" >&2
    return 2
  fi
  subject="$(grep -v '^#' "$file" | sed -e '/^[[:space:]]*$/d' | head -n 1)"
  semantic_check_subject "$subject"
}

# semantic_check_branch_name <name>: returns 0 if valid, otherwise prints why.
semantic_check_branch_name() {
  local branch="$1" skip custom regex skips
  [ -z "$branch" ] && return 0 # detached HEAD

  # [skip] entries are shell-style patterns: main, release/*, dependabot/*
  skips="$(semantic_git_skips)"
  while IFS= read -r skip; do
    # shellcheck disable=SC2254
    case "$branch" in $skip) return 0 ;; esac
  done <<<"$skips"

  custom="$(semantic_git_config branch.pattern "")"
  if [ -n "$custom" ]; then
    regex="$custom"
  else
    regex="$(semantic_git_ticket_pattern)[_/][a-z0-9]+(-[a-z0-9]+)*\$"
  fi

  if printf '%s\n' "$branch" | grep -E -q "$regex"; then
    return 0
  fi
  if [ -n "$custom" ]; then
    semantic_check_fail "Invalid branch name: \"$branch\"" \
      "expected: a name matching branch.pattern in .semantic-git" \
      "pattern:  $regex"
  else
    semantic_check_fail "Invalid branch name: \"$branch\"" \
      "expected: <TICKET>/<kebab-case-description>, e.g. ABC-123/fix-login" \
      "pattern:  $regex"
  fi
}

semantic_check_branch_cmd() {
  local branch="${1:-}"
  [ -z "$branch" ] && branch="$(semantic_git_branch)"
  semantic_check_branch_name "$branch" && echo "✔ branch \"$branch\" follows the standard"
}

semantic_check_range() {
  local range="${1:-}" revs=() sha subject out shas total=0 bad=0

  if [ -n "$range" ]; then
    revs=("$range")
  elif git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null 2>&1; then
    revs=('@{upstream}..HEAD')
  else
    revs=(-n 1 HEAD)
  fi

  shas="$(git rev-list --no-merges "${revs[@]}")" || return 1
  while IFS= read -r sha; do
    [ -z "$sha" ] && continue
    total=$((total + 1))
    subject="$(git log -1 --format=%s "$sha")"
    if ! out="$(semantic_check_subject "$subject" 2>&1)"; then
      bad=$((bad + 1))
      printf '%s\n' "$out" | sed "s/^/${sha:0:7} /" >&2
    fi
  done <<<"$shas"

  if [ "$bad" -gt 0 ]; then
    echo "$bad of $total commit(s) do not follow the standard" >&2
    return 1
  fi
  echo "✔ $total commit(s) follow the standard"
}

semantic_hooks_dir() {
  local dir
  dir="$(git rev-parse --git-path hooks)"
  case "$dir" in /*) ;; *) dir="$(pwd)/$dir" ;; esac
  printf '%s\n' "$dir"
}

semantic_hooks() {
  local action="${1:-}" force=0 dir hook
  [ $# -gt 0 ] && shift
  [ "${1:-}" = "--force" ] && force=1
  dir="$(semantic_hooks_dir)"
  hook="$dir/commit-msg"

  case "$action" in
    install)
      if [ -e "$hook" ] && ! grep -q "$SEMANTIC_GIT_HOOK_MARKER" "$hook" && [ "$force" -ne 1 ]; then
        semantic_check_fail "A commit-msg hook already exists: $hook" \
          "re-run with --force to replace it, or call" \
          "'git semantic check-message \"\$1\"' from your existing hook."
        return 1
      fi
      mkdir -p "$dir"
      cat >"$hook" <<'HOOK'
#!/bin/sh
# semantic-git-hook (managed by 'git semantic hooks install')
# git runs hooks from the top of the working tree, so $PWD is the project root.
PATH="$PWD/node_modules/.bin:$PATH"
command -v git-semantic >/dev/null 2>&1 || exit 0
exec git-semantic check-message "$1"
HOOK
      chmod +x "$hook"
      echo "✔ installed commit-msg hook: $hook"
      ;;
    uninstall)
      if [ -e "$hook" ] && grep -q "$SEMANTIC_GIT_HOOK_MARKER" "$hook"; then
        rm -f "$hook"
        echo "✔ removed commit-msg hook"
      else
        echo "No semantic-git hook to remove"
      fi
      ;;
    status)
      if [ -e "$hook" ] && grep -q "$SEMANTIC_GIT_HOOK_MARKER" "$hook"; then
        echo "installed: $hook"
      else
        echo "not installed"
        return 1
      fi
      ;;
    *)
      echo "usage: git semantic hooks <install [--force]|uninstall|status>" >&2
      return 2
      ;;
  esac
}

semantic_types_list() {
  local t desc mark
  semantic_warn_invalid_types
  while IFS= read -r t; do
    desc="$(semantic_git_type_description "$t")"
    mark=""
    case " $SEMANTIC_GIT_DEFAULT_TYPES " in *" $t "*) ;; *) mark=" (custom)" ;; esac
    printf '%-12s %s%s\n' "$t" "$desc" "$mark"
  done <<<"$(semantic_git_types)"
}

# --- commit commands for custom types (git aliases, local to this clone) -----

SEMANTIC_GIT_ALIAS_MARKER="semantic-git-alias"

# The alias adds node_modules/.bin to PATH, like the hook does, so it works
# outside npm scripts too (terminals, Git GUIs). git runs aliases from the top
# of the working tree, so $PWD is the project root; we avoid
# `git rev-parse --show-toplevel` because it returns "D:/..." on Windows, whose
# colon breaks PATH. It calls git-semantic through the shell rather than
# `git semantic`, and sets PATH in its own statement, because Git Bash looks a
# command up with the old PATH when the assignment is only a prefix of it.
# shellcheck disable=SC2016 # the $(...) and $PATH must stay literal in the alias
semantic_alias_value() {
  printf '!: %s; PATH="$PWD/node_modules/.bin:$PATH"; git-semantic commit %s' \
    "$SEMANTIC_GIT_ALIAS_MARKER" "$1"
}

# Names of the aliases that semantic-git created in this clone.
semantic_managed_aliases() {
  git config --local --get-regexp '^alias\.' 2>/dev/null |
    sed -n "s/^alias\\.\\([^ ]*\\) .*$SEMANTIC_GIT_ALIAS_MARKER.*/\\1/p" || true
}

semantic_sync() {
  local allowed builtin_cmds name type current desired
  allowed="$(semantic_git_types)"
  builtin_cmds="$(git --list-cmds=builtins,main 2>/dev/null || true)"
  semantic_warn_invalid_types

  # drop aliases of types that are no longer allowed
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    if ! printf '%s\n' "$allowed" | grep -qx -- "$name"; then
      git config --local --unset "alias.$name"
      echo "- removed: git $name"
    fi
  done <<<"$(semantic_managed_aliases)"

  # add the missing ones
  while IFS= read -r type; do
    [ -n "$type" ] || continue
    # git's own commands win over aliases, so a short command is impossible
    if printf '%s\n' "$builtin_cmds" | grep -qx -- "$type"; then
      echo "! skipped \"$type\": git already has a '$type' command; use: git semantic commit $type" >&2
      continue
    fi
    # already a command (the built-in types ship a git-<type> executable)
    if command -v "git-$type" >/dev/null 2>&1; then continue; fi
    current="$(git config --local --get "alias.$type" 2>/dev/null || true)"
    if [ -n "$current" ] && [[ $current != *"$SEMANTIC_GIT_ALIAS_MARKER"* ]]; then
      echo "! skipped \"$type\": you already have an alias.$type" >&2
      continue
    fi
    desired="$(semantic_alias_value "$type")"
    if [ "$current" != "$desired" ]; then
      git config --local "alias.$type" "$desired"
      echo "+ added: git $type"
    fi
  done <<<"$allowed"
  return 0
}

semantic_setup() {
  local rc=0
  semantic_hooks install "$@" || rc=1
  semantic_sync || rc=1
  return "$rc"
}

semantic_commit_cmd() {
  local type="${1:-}"
  case "$type" in
    "" | -h | --help)
      echo "usage: git semantic commit <type> [--dry-run] [<git commit options>] [<message>...]" >&2
      echo "types: $(semantic_git_types | paste -sd' ' -)" >&2
      [ -n "$type" ] && return 0
      return 2
      ;;
  esac
  shift
  if ! semantic_git_types | grep -qx -- "$type"; then
    semantic_check_fail "Unknown type \"$type\"" \
      "allowed: $(semantic_git_types | paste -sd' ' -)" \
      "add it to the [types] section of .semantic-git"
    return 2
  fi
  semantic_git_main "$type" "$@"
}

semantic_check_init() {
  local root file
  root="$(git rev-parse --show-toplevel)"
  file="$root/.semantic-git"
  if [ -e "$file" ]; then
    echo ".semantic-git already exists: $file" >&2
    return 1
  fi
  cat >"$file" <<'TEMPLATE'
# semantic-git configuration. Commit this file so the whole team shares it.
# Docs: https://marcllobet.github.io/semantic-git/configuration.html

[ticket]
# Regex that finds the ticket at the start of a branch name.
pattern  = ^[A-Z][A-Z0-9]*-[0-9]+
# Reject commits and branches without a ticket?
required = false

[types]
# Allowed commit types: a name, then a description. Uncomment the ones you want.
# After changing the list, run `git semantic sync` (or `git semantic setup` in
# your "prepare" script) to get a `git <type>` command for each one.
# "release" is what semantic-release and release-please usually do with a type.

# Conventional Commits (on by default)
# release: minor
feat      A new feature
# release: patch
fix       A bug fix
perf      A performance improvement
# release: none
refactor  A change that neither fixes a bug nor adds a feature
docs      Documentation only
style     Formatting, with no change in behavior
test      Adding or fixing tests
build     Build system or dependency changes
ci        CI configuration
chore     Maintenance that changes neither source nor tests

# More types
# release: patch
# security  A security fix
# hotfix    An urgent production fix
# revert    Reverts an earlier commit
# release: none
# wip       Work in progress
# i18n      Translations

# Keep a Changelog
# added       Something new
# changed     A change to existing behavior
# deprecated  Something that will be removed
# removed     Something that was removed
# fixed       A bug fix

[skip]
# Branches that are never checked (shell-style patterns, one per line).
main
master
develop
# release/*
# dependabot/*

# [branch]
# Replace the default "<TICKET>/<kebab-case>" rule with your own regex:
# pattern = ^(feature|bugfix)/[a-z0-9-]+$
TEMPLATE
  echo "✔ created $file"
}

semantic_config_show() {
  local file
  file="$(semantic_git_config_file)"
  echo "config file:     ${file:-<none, using defaults>}"
  echo "ticket.pattern:  $(semantic_git_ticket_pattern)"
  echo "ticket.required: $(semantic_git_config ticket.required false)"
  echo "types:           $(semantic_git_types | paste -sd' ' -)"
  echo "skip:            $(semantic_git_skips | paste -sd' ' -)"
  echo "branch.pattern:  $(semantic_git_config branch.pattern "<default>")"
}

# semantic_check_main [command] [args...]
semantic_check_main() {
  local cmd="${1:-}"
  [ $# -gt 0 ] && shift

  case "$cmd" in
    "" | -h | --help | help)
      semantic_check_usage
      return 0
      ;;
    --version)
      echo "semantic-git $(semantic_git_version)"
      return 0
      ;;
  esac

  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "git semantic: not a git repository" >&2
    return 128
  fi

  case "$cmd" in
    check) semantic_check_range "$@" ;;
    check-message) semantic_check_message_file "$@" ;;
    check-branch) semantic_check_branch_cmd "$@" ;;
    hooks) semantic_hooks "$@" ;;
    setup) semantic_setup "$@" ;;
    sync) semantic_sync ;;
    commit) semantic_commit_cmd "$@" ;;
    types) semantic_types_list ;;
    init) semantic_check_init ;;
    config) semantic_config_show ;;
    *)
      echo "git semantic: unknown command '$cmd'" >&2
      semantic_check_usage >&2
      return 2
      ;;
  esac
}
