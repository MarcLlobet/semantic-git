# shellcheck shell=bash
# semantic-git checks, hooks and config helpers behind `git semantic`.
# Requires lib/semantic-git.sh to be sourced first. Compatible with bash 3.2+.

SEMANTIC_GIT_DEFAULT_TYPES="feat fix chore test refactor docs style perf build ci"
SEMANTIC_GIT_DEFAULT_EXEMPT_BRANCHES="main master develop"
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
  init                    Create a documented .semantic-git file in the repository.
  config                  Show the effective configuration.

Options:
  -h, --help              Show this help.
  --version               Show the semantic-git version.

Checks exit with status 1 when something does not conform, so they can be used
in CI. Configuration lives in .semantic-git (same syntax as .gitconfig).
USAGE
}

semantic_git_types() {
  # shellcheck disable=SC2086
  semantic_git_config_all commit.type $SEMANTIC_GIT_DEFAULT_TYPES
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
  local branch="$1" exempt custom regex exempt_list
  [ -z "$branch" ] && return 0 # detached HEAD

  # shellcheck disable=SC2086
  exempt_list="$(semantic_git_config_all branch.exempt $SEMANTIC_GIT_DEFAULT_EXEMPT_BRANCHES)"
  while IFS= read -r exempt; do
    [ "$branch" = "$exempt" ] && return 0
  done <<<"$exempt_list"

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
root="$(git rev-parse --show-toplevel 2>/dev/null)" && PATH="$root/node_modules/.bin:$PATH"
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

semantic_check_init() {
  local root file t
  root="$(git rev-parse --show-toplevel)"
  file="$root/.semantic-git"
  if [ -e "$file" ]; then
    echo ".semantic-git already exists: $file" >&2
    return 1
  fi
  {
    cat <<'HEAD'
# semantic-git configuration (same syntax as .gitconfig). Commit this file so
# the whole team shares the same rules.
# Docs: https://github.com/MarcLlobet/semantic-git#configuration

[ticket]
	# ERE matched at the start of the branch name to find the ticket.
HEAD
    printf '\tpattern = %s\n' "$SEMANTIC_GIT_DEFAULT_TICKET_PATTERN"
    cat <<'MID'
	# When true, commits and branches must carry a ticket.
	required = false

[commit]
	# Allowed commit types.
MID
    for t in $SEMANTIC_GIT_DEFAULT_TYPES; do printf '\ttype = %s\n' "$t"; done
    cat <<'TAIL'

[branch]
	# Branches that are always allowed (repeat the key for more).
	exempt = main
	exempt = master
	exempt = develop
	# Replace the default "<TICKET>/<kebab-case>" rule with your own ERE:
	# pattern = ^(feature|bugfix)/[a-z0-9-]+$
TAIL
  } >"$file"
  echo "✔ created $file"
}

semantic_config_show() {
  local file
  file="$(semantic_git_config_file)"
  echo "config file:     ${file:-<none, using defaults>}"
  echo "ticket.pattern:  $(semantic_git_ticket_pattern)"
  echo "ticket.required: $(semantic_git_config ticket.required false)"
  echo "commit.type:     $(semantic_git_types | paste -sd' ' -)"
  # shellcheck disable=SC2086
  echo "branch.exempt:   $(semantic_git_config_all branch.exempt $SEMANTIC_GIT_DEFAULT_EXEMPT_BRANCHES | paste -sd' ' -)"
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
    init) semantic_check_init ;;
    config) semantic_config_show ;;
    *)
      echo "git semantic: unknown command '$cmd'" >&2
      semantic_check_usage >&2
      return 2
      ;;
  esac
}
