# shellcheck shell=bash
# semantic-git core library: .semantic-git parsing and the commit message logic.
# Compatible with bash 3.2+.

SEMANTIC_GIT_ROOT="$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# The version lives only in package.json.
semantic_git_version() {
  sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$SEMANTIC_GIT_ROOT/package.json" 2>/dev/null | head -n 1
}

# Default regex (ERE) matched at the start of the branch name to find the ticket.
SEMANTIC_GIT_DEFAULT_TICKET_PATTERN='^[A-Z][A-Z0-9]*-[0-9]+'

# Prints the path of the repository's .semantic-git config file, if present.
semantic_git_config_file() {
  local root
  root="$(git rev-parse --show-toplevel 2>/dev/null)" || return 0
  [ -f "$root/.semantic-git" ] && printf '%s\n' "$root/.semantic-git"
  return 0
}

# --- reading .semantic-git ---------------------------------------------------
# Plain text: [sections] containing either "key = value" lines or a bare list
# (one entry per line). A line starting with # is a comment, and so is the part
# of a line after whitespace + #. Values are taken literally: no escaping.

# semantic_git_section <name>: the lines of a section, trimmed, without comments.
semantic_git_section() {
  local file
  file="$(semantic_git_config_file)"
  [ -n "$file" ] || return 0
  awk -v want="$1" '
    { sub(/\r$/, "") }
    /^[[:space:]]*(#|$)/ { next }
    /^[[:space:]]*\[.*\][[:space:]]*(#.*)?$/ {
      name = $0
      sub(/^[[:space:]]*\[/, "", name)
      sub(/\].*$/, "", name)
      cur = tolower(name)
      next
    }
    cur == want {
      line = $0
      sub(/^[[:space:]]+/, "", line)
      sub(/[[:space:]]+#.*$/, "", line)
      sub(/[[:space:]]+$/, "", line)
      if (line != "") print line
    }
  ' "$file"
}

# semantic_git_config <section.key> <default>: a "key = value" setting.
semantic_git_config() {
  local section="${1%%.*}" key="${1#*.}" default="$2" value
  value="$(semantic_git_section "$section" | awk -v k="$key" '
    {
      i = index($0, "=")
      if (i == 0) next
      name = substr($0, 1, i - 1)
      gsub(/[[:space:]]/, "", name)
      if (name == k) {
        v = substr($0, i + 1)
        sub(/^[[:space:]]+/, "", v)
        print v
        exit
      }
    }')"
  printf '%s\n' "${value:-$default}"
}

# semantic_git_config_true <section.key> <default>: succeeds if the setting is true.
semantic_git_config_true() {
  case "$(semantic_git_config "$1" "$2")" in
    true | yes | on | 1) return 0 ;;
    *) return 1 ;;
  esac
}

# One-line description of a commit type: the text after its name in [types] or,
# for the built-in types, a default.
semantic_git_type_description() {
  local type="$1" desc
  desc="$(semantic_git_section types | awk -v t="$type" '
    $1 == t { $1 = ""; sub(/^[[:space:]]+/, ""); print; exit }')"
  if [ -z "$desc" ]; then
    case "$type" in
      feat) desc="A new feature" ;;
      fix) desc="A bug fix" ;;
      chore) desc="Maintenance that changes neither source nor tests" ;;
      test) desc="Adding or fixing tests" ;;
      refactor) desc="A change that neither fixes a bug nor adds a feature" ;;
      docs) desc="Documentation only" ;;
      style) desc="Formatting, with no change in behavior" ;;
      perf) desc="A performance improvement" ;;
      build) desc="Build system or dependency changes" ;;
      ci) desc="CI configuration" ;;
    esac
  fi
  printf '%s\n' "$desc"
}

# Ticket pattern precedence: env var > .semantic-git > default.
semantic_git_ticket_pattern() {
  if [ -n "${SEMANTIC_GIT_TICKET_PATTERN:-}" ]; then
    printf '%s\n' "$SEMANTIC_GIT_TICKET_PATTERN"
  else
    semantic_git_config ticket.pattern "$SEMANTIC_GIT_DEFAULT_TICKET_PATTERN"
  fi
}

semantic_git_usage() {
  local type="$1" desc
  desc="$(semantic_git_type_description "$type")"
  cat <<USAGE
Usage: git ${type} [--dry-run] [<git commit options>] [<message>...]

Creates a "${type}" commit${desc:+ ($desc)} with a consistent message:

  ${type}(TICKET): <message>   on a ticket branch, e.g. ABC-123/my-change
  ${type}: <message>           on any other branch

Without <message>, the branch description is used on a ticket branch,
otherwise "add ${type}".

Options:
  --dry-run   Print the commit message and exit without committing.
  -h, --help  Show this help. Prefer -h: git itself intercepts "--help".
  --version   Show the semantic-git version.
  --          Treat everything after it as part of the message.

Any other option starting with "-" is passed to 'git commit'
(for example: git ${type} -a "message", git ${type} --amend).

Configuration (see 'git semantic init'):
  .semantic-git                Per-repository settings (types, ticket, skipped branches).
  SEMANTIC_GIT_TICKET_PATTERN  ERE matching the ticket at the start of the
                               branch name (default: ${SEMANTIC_GIT_DEFAULT_TICKET_PATTERN}).
USAGE
}

# Prints the current branch name, or nothing when HEAD is detached.
semantic_git_branch() {
  git symbolic-ref --short HEAD 2>/dev/null || true
}

# Prints the ticket (e.g. ABC-123) at the start of the given branch, if any.
semantic_git_ticket() {
  printf '%s\n' "$1" | grep -E -o "$(semantic_git_ticket_pattern)" | head -n 1 || true
}

# Prints the human readable description encoded in the branch name.
semantic_git_description() {
  local branch="$1" ticket="$2" rest
  rest="${branch#"$ticket"}"
  rest="${rest#[-_/]}"
  rest="${rest//[_\/]/ }"
  rest="${rest//-/ }"
  printf '%s\n' "$rest"
}

# semantic_git_message <type> [message words...]
semantic_git_message() {
  local type="$1"
  shift
  local custom="$*" branch ticket description scope="" text=""

  branch="$(semantic_git_branch)"
  ticket="$(semantic_git_ticket "$branch")"

  if [ -n "$ticket" ]; then
    scope="($ticket)"
    description="$(semantic_git_description "$branch" "$ticket")"
    text="$description"
  fi
  [ -n "$custom" ] && text="$custom"
  [ -z "$text" ] && text="add $type"

  printf '%s%s: %s\n' "$type" "$scope" "$text"
}

# semantic_git_main <type> [args...]
semantic_git_main() {
  local type="$1"
  shift
  local dry_run=0 message_words=() commit_opts=() end_of_options=0 arg

  for arg in "$@"; do
    if [ "$end_of_options" -eq 1 ]; then
      message_words+=("$arg")
      continue
    fi
    case "$arg" in
      --help | -h)
        semantic_git_usage "$type"
        return 0
        ;;
      --version)
        echo "semantic-git $(semantic_git_version)"
        return 0
        ;;
      --dry-run) dry_run=1 ;;
      --) end_of_options=1 ;;
      -*) commit_opts+=("$arg") ;;
      *) message_words+=("$arg") ;;
    esac
  done

  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "git ${type}: not a git repository" >&2
    return 128
  fi

  if semantic_git_config_true ticket.required false &&
    [ -z "$(semantic_git_ticket "$(semantic_git_branch)")" ]; then
    echo "git ${type}: ticket.required is set but the current branch has no ticket" >&2
    echo "  rename the branch (e.g. ABC-123/short-description) or relax .semantic-git" >&2
    return 1
  fi

  local message
  message="$(semantic_git_message "$type" ${message_words[@]+"${message_words[@]}"})"

  if [ "$dry_run" -eq 1 ]; then
    printf '%s\n' "$message"
    return 0
  fi

  echo "git commit -m \"$message\""
  git commit ${commit_opts[@]+"${commit_opts[@]}"} -m "$message"
}
