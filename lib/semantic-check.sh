# shellcheck shell=bash
# semantic-git checks, hooks and generated commands behind `git semantic`.
# Requires lib/semantic-git.sh to be sourced first. Compatible with bash 3.2+.

SEMANTIC_GIT_HOOK_MARKER="# semantic-git-hook"
SEMANTIC_GIT_ALIAS_MARKER="semantic-git-alias"

semantic_check_usage() {
  cat <<'USAGE'
Usage: git semantic <command> [options]

Commands:
  setup                   Install the commit-msg hook and generate a "git <type>"
                          command for every type in .semantic-git.json. Run it from your
                          "prepare" script.
  sync                    Only generate the "git <type>" commands.
  check [<range>]         Check commit subjects in a range (default: commits not
                          yet pushed, or the last commit when there is no upstream).
  check-message <file>    Check the message in <file> (used by the commit-msg hook).
  <type> [args]           Commit with any allowed type, as git <type> does: for a
                          type that clashes with git (merge), or before setup.
  commit <type> [args]    The same, for a type named like a command above.
  types                   List the allowed types and their descriptions.
  hooks install [--force] Install only the commit-msg hook.
  hooks uninstall         Remove the hook installed by semantic-git.
  hooks status            Show whether the hook is installed.
  init [angular]          The starter configuration: .semantic-git.json (feat and fix,
                          or the 11 types of the Angular convention), prepare, setup.
  config                  Show the effective configuration.

Options:
  -h, --help              Show this help.
  --version               Show the semantic-git version.

Checks exit with status 1 when something does not conform, so they can be used
in CI. Configuration lives in .semantic-git.json.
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

# Allowed types: exactly what [types] lists.
semantic_git_types() {
  semantic_git_declared_types | grep -E '^[a-z][a-z0-9]*$' || true
}

semantic_check_fail() {
  printf '✖ %s\n' "$1" >&2
  shift
  local line
  for line in "$@"; do printf '  %s\n' "$line" >&2; done
  return 1
}

# semantic_check_is_skipped <subject> [<author>]: bots (dependabot, renovate, ...)
# write their own messages. A [skip] entry matches the start of the author name
# or of the subject.
semantic_check_is_skipped() {
  local subject="$1" author="${2:-}" prefix
  while IFS= read -r prefix; do
    [ -n "$prefix" ] || continue
    case "$subject" in "$prefix"*) return 0 ;; esac
    case "$author" in "$prefix"*) return 0 ;; esac
  done <<<"$(semantic_git_section skip)"
  return 1
}

# semantic_check_subject <subject> [<author>]: returns 0 if valid, otherwise prints why.
semantic_check_subject() {
  local subject="$1" author="${2:-}" types regex scope

  # messages that git itself writes
  case "$subject" in
    "Merge "* | "Revert "* | "fixup! "* | "squash! "* | "amend! "*) return 0 ;;
  esac
  semantic_check_is_skipped "$subject" "$author" && return 0

  types="$(semantic_git_types | paste -sd'|' -)"
  if [ -z "$types" ]; then
    semantic_check_fail "No commit types are allowed yet: \"$subject\"" \
      "list the ones you want under \"types\" in .semantic-git.json" \
      "git semantic init writes one with feat and fix"
    return 1
  fi
  regex="^(${types})(\\(([^)]+)\\))?(!)?: (.+)\$"

  if ! [[ $subject =~ $regex ]]; then
    semantic_check_fail "Invalid commit message: \"$subject\"" \
      "expected: <type>(<scope>): <description>" \
      "types:    $(semantic_git_types | paste -sd' ' -)" \
      "example:  $(semantic_git_types | head -n 1)(ABC-123): handle empty cart"
    return 1
  fi

  if semantic_git_config_true ticket.required false; then
    scope="${BASH_REMATCH[3]}"
    if [ -z "$scope" ] || [ "$(semantic_git_ticket "$scope")" != "$scope" ]; then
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
  # the GitHub Action sets the author when it checks a pull request title
  semantic_check_subject "$subject" "${SEMANTIC_GIT_AUTHOR:-}"
}

semantic_check_range() {
  local range="${1:-}" revs=() sha subject author out shas total=0 bad=0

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
    author="$(git log -1 --format=%an "$sha")"
    if ! out="$(semantic_check_subject "$subject" "$author" 2>&1)"; then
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

# --- the commit-msg hook -------------------------------------------------------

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
      # The hook calls the exact git-semantic that installed it, so it needs no
      # PATH. It stays quiet if that install was removed (re-run setup to fix).
      # shellcheck disable=SC2016 # $tool and $1 must stay literal in the hook
      {
        printf '#!/bin/sh\n'
        printf '%s (managed by "git semantic hooks install")\n' "$SEMANTIC_GIT_HOOK_MARKER"
        printf 'tool="%s/bin/git-semantic"\n' "$SEMANTIC_GIT_ROOT"
        printf '[ -x "$tool" ] || exit 0\n'
        printf 'exec "$tool" check-message "$1"\n'
      } >"$hook"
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

# The allowed types on one line, or "(none)".
semantic_types_inline() {
  local types
  types="$(semantic_git_types | paste -sd' ' -)"
  printf '%s\n' "${types:-(none)}"
}

semantic_types_list() {
  local t
  semantic_warn_invalid_types
  if [ -z "$(semantic_git_types)" ]; then
    echo "No types in .semantic-git.json yet: list them under \"types\"." >&2
    return 0
  fi
  while IFS= read -r t; do
    printf '%-12s %s\n' "$t" "$(semantic_git_type_description "$t")"
  done <<<"$(semantic_git_types)"
}

# --- the generated "git <type>" commands ---------------------------------------
#
# Nothing is shipped for them: `git semantic sync` writes one tiny executable per
# type listed in .semantic-git into <repo>/.git/semantic-git/bin. That folder is
# inside .git, so it is local to this clone, shared by its worktrees, and can
# never be committed. Git only finds `git-<name>` executables on PATH, and that
# folder is not on it, so every command also gets a git alias pointing at it.
# No `prepare`, no commands.

semantic_commands_dir() {
  local common
  common="$(git rev-parse --git-common-dir)" || return 1
  printf '%s/semantic-git/bin\n' "$(cd "$common" && pwd)"
}

# The alias runs the generated executable (git appends the arguments).
semantic_alias_value() {
  printf '!: %s; exec "%s/git-%s"' "$SEMANTIC_GIT_ALIAS_MARKER" "$1" "$2"
}

# Names of the type aliases that semantic-git created in this clone (not
# alias.semantic, which is not a type).
semantic_managed_aliases() {
  git config --local --get-regexp '^alias\.' 2>/dev/null |
    sed -n "s/^alias\\.\\([^ ]*\\) .*$SEMANTIC_GIT_ALIAS_MARKER.*/\\1/p" |
    grep -vx semantic || true
}

# alias.semantic, so that `git semantic` works in this clone even when
# git-semantic isn't on PATH (installed in node_modules). Git runs an alias only
# when no git-semantic is found, so a global install still wins.
semantic_alias_self() {
  local current desired
  current="$(git config --local --get alias.semantic 2>/dev/null || true)"
  [ -z "$current" ] || [[ $current == *"$SEMANTIC_GIT_ALIAS_MARKER"* ]] || return 0
  desired="$(printf '!: %s; exec "%s/bin/git-semantic"' "$SEMANTIC_GIT_ALIAS_MARKER" "$SEMANTIC_GIT_ROOT")"
  [ "$current" = "$desired" ] || git config --local alias.semantic "$desired"
}

# semantic_write_command <dir> <type>: writes <dir>/git-<type>.
# The executable calls the git-semantic that generated it, so it needs no PATH.
semantic_write_command() {
  local file="$1/git-$2"
  {
    printf '#!/bin/sh\n'
    printf '# semantic-git-command (generated by "git semantic sync", do not edit)\n'
    printf 'exec "%s/bin/git-semantic" commit %s "$@"\n' "$SEMANTIC_GIT_ROOT" "$2"
  } >"$file"
  chmod +x "$file"
}

# What follows "git semantic" to commit with a type: the type itself, or
# "commit <type>" when it's named like one of git semantic's own commands.
semantic_type_command() {
  case "$1" in
    setup | sync | check | check-message | commit | types | hooks | init | config | next | changelog | level | help)
      echo "commit $1"
      ;;
    *) echo "$1" ;;
  esac
}

semantic_sync() {
  local dir allowed builtin_cmds stale name type current desired existed f
  dir="$(semantic_commands_dir)"
  allowed="$(semantic_git_types)"
  builtin_cmds="$(git --list-cmds=builtins,main 2>/dev/null || true)"
  semantic_warn_invalid_types
  mkdir -p "$dir"

  # drop the commands of types that are no longer listed
  stale="$(
    {
      for f in "$dir"/git-*; do [ -e "$f" ] && echo "${f##*/git-}"; done
      semantic_managed_aliases
    } | awk 'NF && !seen[$0]++'
  )"
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    if ! printf '%s\n' "$allowed" | grep -qx -- "$name"; then
      rm -f "$dir/git-$name"
      git config --local --unset "alias.$name" 2>/dev/null || true
      echo "- removed: git $name"
    fi
  done <<<"$stale"

  # generate the others
  while IFS= read -r type; do
    [ -n "$type" ] || continue
    # git's own commands win over aliases, so a short command is impossible
    if [ "$type" = semantic ] || printf '%s\n' "$builtin_cmds" | grep -qx -- "$type"; then
      echo "! skipped \"$type\": git already has a '$type' command; use: git semantic $(semantic_type_command "$type")" >&2
      continue
    fi
    current="$(git config --local --get "alias.$type" 2>/dev/null || true)"
    if [ -n "$current" ] && [[ $current != *"$SEMANTIC_GIT_ALIAS_MARKER"* ]]; then
      echo "! skipped \"$type\": you already have an alias.$type" >&2
      continue
    fi
    existed=0
    [ -e "$dir/git-$type" ] && existed=1
    semantic_write_command "$dir" "$type"
    desired="$(semantic_alias_value "$dir" "$type")"
    if [ "$current" != "$desired" ]; then
      git config --local "alias.$type" "$desired"
      existed=0
    fi
    [ "$existed" -eq 1 ] || echo "+ added: git $type"
  done <<<"$allowed"
  [ -n "$allowed" ] || echo "i no types in .semantic-git.json: no git <type> commands"
  semantic_alias_self
  return 0
}

semantic_setup() {
  local rc=0
  if [ -z "$(semantic_git_config_file)" ]; then
    echo "i no .semantic-git.json here, so no commit types are allowed. Run: git semantic init"
  fi
  semantic_hooks install "$@" || rc=1
  semantic_sync || rc=1
  return "$rc"
}

semantic_commit_cmd() {
  local type="${1:-}"
  case "$type" in
    "" | -h | --help)
      echo "usage: git semantic commit <type> [--dry-run] [<git commit options>] [<message>...]" >&2
      echo "types: $(semantic_types_inline)" >&2
      [ -n "$type" ] && return 0
      return 2
      ;;
  esac
  shift
  if ! semantic_git_types | grep -qx -- "$type"; then
    semantic_check_fail "Unknown type \"$type\"" \
      "allowed: $(semantic_types_inline)" \
      "add it under \"types\" in .semantic-git.json"
    return 2
  fi
  semantic_git_main "$type" "$@"
}

# The starter configuration, in one command, and safe to run again:
# 1. a .semantic-git.json with feat and fix (an existing one is kept, and the
#    text format of the first versions is converted)
# 2. in an npm project, "git semantic setup" in the prepare script, so that
#    every `npm install` prepares the clone (an existing prepare keeps its steps)
# 3. the hook and the git <type> commands in this clone (setup)
semantic_check_init() {
  local top file
  top="$(git rev-parse --show-toplevel)"
  file="$top/$SEMANTIC_GIT_CONFIG_NAME"
  if [ -e "$file" ]; then
    echo "✔ kept $SEMANTIC_GIT_CONFIG_NAME: it already exists"
  elif [ -e "$top/.semantic-git" ]; then
    semantic_convert_text_config "$top/.semantic-git" "$file" || return 1
    rm -f "$top/.semantic-git"
    echo "✔ converted .semantic-git to $SEMANTIC_GIT_CONFIG_NAME: commit the change"
  else
    case "${1:-}" in
      "")
        cp "$SEMANTIC_GIT_DEFAULT_CONFIG" "$file"
        echo "✔ created $SEMANTIC_GIT_CONFIG_NAME with feat and fix: edit \"types\" to choose yours"
        ;;
      angular)
        cp "$SEMANTIC_GIT_ROOT/config/angular.semantic-git.json" "$file"
        echo "✔ created $SEMANTIC_GIT_CONFIG_NAME with the 11 types of the Angular convention: edit \"types\" to choose yours"
        ;;
      *)
        echo "git semantic init: unknown starter '$1': leave it out for feat and fix, or use angular" >&2
        return 2
        ;;
    esac
  fi
  [ ! -f "$top/package.json" ] || semantic_prepare_script "$top/package.json" || return 1
  semantic_setup
}

# semantic_prepare_script <package.json>: adds "git semantic setup" to its prepare
# script. It keeps the file's indentation and any other prepare step.
semantic_prepare_script() {
  if ! command -v node >/dev/null 2>&1; then
    echo "! no node here to edit package.json: add \"prepare\": \"git semantic setup\" yourself" >&2
    return 0
  fi
  node - "$1" <<'JS'
const fs = require("fs");
const file = process.argv[2];
const text = fs.readFileSync(file, "utf8");
const pkg = JSON.parse(text);
const step = "git semantic setup";
const prepare = (pkg.scripts && pkg.scripts.prepare) || "";
if (prepare.includes(step)) {
  console.log("✔ kept the prepare script: it already runs " + step);
  process.exit(0);
}
pkg.scripts = { ...pkg.scripts, prepare: prepare ? `${prepare} && ${step}` : step };
const indent = (text.match(/^[ \t]+(?=")/m) || ["  "])[0];
fs.writeFileSync(file, JSON.stringify(pkg, null, indent) + (text.endsWith("\n") ? "\n" : ""));
console.log(`✔ added "${step}" to the prepare script in package.json`);
JS
}

# semantic_convert_text_config <text file> <json file>: the old text format, as JSON.
semantic_convert_text_config() {
  local types skip required
  types="$(semantic_git_section_of "$1" types)"
  skip="$(semantic_git_section_of "$1" skip)"
  required="$(semantic_git_value_of "$1" ticket required)"
  {
    # shellcheck disable=SC2016 # "$schema" is a JSON key, not a variable
    printf '{\n  "$schema": "%s",\n  "types": {' "$SEMANTIC_GIT_SCHEMA_URL"
    local first=1 name desc
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      name="${line%%[[:space:]]*}"
      desc="$(printf '%s' "${line#"$name"}" | sed 's/^[[:space:]]*//')"
      [ "$first" -eq 1 ] || printf ','
      first=0
      printf '\n    "%s": { "description": "%s" }' "$name" "$(semantic_json_escape "$desc")"
    done <<<"$types"
    printf '\n  },\n  "skip": ['
    first=1
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      [ "$first" -eq 1 ] || printf ', '
      first=0
      printf '"%s"' "$(semantic_json_escape "$line")"
    done <<<"$skip"
    printf ']'
    case "$required" in
      true | yes | on | 1) printf ',\n  "ticket": { "required": true }' ;;
    esac
    printf '\n}\n'
  } >"$2"
}

semantic_json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

semantic_config_show() {
  local file
  file="$(semantic_git_config_file)"
  echo "config file:     ${file:-<none>}"
  echo "ticket.required: $(semantic_git_config ticket.required false)"
  echo "types:           $(semantic_types_inline)"
  echo "skip:            $(semantic_git_section skip | paste -sd',' - | sed 's/,/, /g')"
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
    hooks) semantic_hooks "$@" ;;
    setup) semantic_setup "$@" ;;
    sync) semantic_sync ;;
    commit) semantic_commit_cmd "$@" ;;
    types) semantic_types_list ;;
    init) semantic_check_init "$@" ;;
    config) semantic_config_show ;;
    *)
      # git semantic <type>: the same as git <type>, for a type whose command
      # can't exist (git has its own "merge"), or before setup has run.
      if semantic_git_types | grep -qx -- "$cmd"; then
        semantic_git_main "$cmd" "$@"
        return
      fi
      echo "git semantic: unknown command '$cmd'" >&2
      semantic_check_usage >&2
      return 2
      ;;
  esac
}
