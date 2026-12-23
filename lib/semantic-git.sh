# shellcheck shell=bash
# semantic-git core library: .semantic-git parsing and the commit message logic.
# Compatible with bash 3.2+.

SEMANTIC_GIT_ROOT="$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# The version lives only in package.json.
semantic_git_version() {
  sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$SEMANTIC_GIT_ROOT/package.json" 2>/dev/null | head -n 1
}

# The template that ships with the package. `git semantic init` copies it, and
# nothing else reads it: a repository allows exactly the types its own config
# lists, and with none, no commit passes.
# shellcheck disable=SC2034 # read by semantic-check.sh
SEMANTIC_GIT_DEFAULT_CONFIG="$SEMANTIC_GIT_ROOT/config/default.semantic-git.json"

# The config file, which `git semantic init` writes. The text format of the first
# versions, .semantic-git, is still read when there is no JSON file.
SEMANTIC_GIT_CONFIG_NAME=".semantic-git.json"
# shellcheck disable=SC2034 # read by semantic-check.sh
SEMANTIC_GIT_SCHEMA_URL="https://marcllobet.github.io/semantic-git/schema.json"

# Prints the path of the repository's config file, if there is one.
semantic_git_config_file() {
  local root
  root="$(git rev-parse --show-toplevel 2>/dev/null)" || return 0
  if [ -f "$root/$SEMANTIC_GIT_CONFIG_NAME" ]; then
    printf '%s\n' "$root/$SEMANTIC_GIT_CONFIG_NAME"
  elif [ -f "$root/.semantic-git" ]; then
    printf '%s\n' "$root/.semantic-git"
  fi
  return 0
}

# semantic_git_json_to_text <file>: the JSON config in the text format below, with
# jq (fast), else node. Without either, it says what to install.
semantic_git_json_to_text() {
  if command -v jq >/dev/null 2>&1; then
    jq -r '
      def desc: if type == "string" then . else (.description // "") end;
      def rel: if type == "object" and ((.release // "") as $r | ["patch", "minor", "major"] | index($r)) then .release else "none" end;
      (.types // {} | to_entries) as $t
      | "[types]", ($t[] | "\(.key)  \(.value | desc)" | sub(" +$"; "")),
        "[release]", ($t[] | "\(.key) = \(.value | rel)"),
        "[skip]", ((.skip // [])[]),
        "[ticket]", (if .ticket.required == true then "required = true" else empty end)
    ' "$1" 2>/dev/null || {
      echo "✖ $1 is not valid JSON" >&2
      return 1
    }
  elif command -v node >/dev/null 2>&1; then
    node "$SEMANTIC_GIT_ROOT/lib/config-json.js" "$1"
  else
    echo "✖ reading $1 needs jq or node: install one of them" >&2
    return 1
  fi
}

# semantic_git_text_of <file>: a config file in the text format. A JSON file is
# converted once and kept in .git/semantic-git until it changes.
semantic_git_text_of() {
  case "$1" in
    *.json) ;;
    *)
      cat "$1"
      return 0
      ;;
  esac
  local cache sum
  sum="$(cksum <"$1")"
  cache="$(git rev-parse --git-dir 2>/dev/null)/semantic-git/config.cache"
  if [ -f "$cache" ] && [ "$(head -n 1 "$cache")" = "# $sum" ]; then
    tail -n +2 "$cache"
    return 0
  fi
  local text
  text="$(semantic_git_json_to_text "$1")" || return 0
  if mkdir -p "${cache%/*}" 2>/dev/null; then
    printf '# %s\n%s\n' "$sum" "$text" >"$cache" 2>/dev/null || true
  fi
  printf '%s\n' "$text"
}

# --- reading .semantic-git ---------------------------------------------------
# Plain text: [sections] containing either "key = value" lines or a bare list
# (one entry per line). A line starting with # is a comment, and so is the part
# of a line after whitespace + #. Values are taken literally: no escaping.

# semantic_git_section_of <file> <name>: the lines of a section of one file,
# trimmed and without comments.
semantic_git_section_of() {
  [ -f "$1" ] || return 0
  semantic_git_text_of "$1" | awk -v want="$2" '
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
  '
}

# semantic_git_section <name>: a section of the repository's config. A
# section that is missing or empty has nothing in it: there are no defaults.
semantic_git_section() {
  semantic_git_section_of "$(semantic_git_config_file)" "$1"
}

# semantic_git_value_of <file> <section> <key>: a "key = value" line of one file.
semantic_git_value_of() {
  semantic_git_section_of "$1" "$2" | awk -v k="$3" '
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
    }'
}

# semantic_git_config <section.key> <fallback>: a "key = value" setting of the
# repository's .semantic-git, else <fallback>.
semantic_git_config() {
  local section="${1%%.*}" key="${1#*.}" value
  value="$(semantic_git_value_of "$(semantic_git_config_file)" "$section" "$key")"
  printf '%s\n' "${value:-$2}"
}

# semantic_git_config_true <section.key> <default>: succeeds if the setting is true.
semantic_git_config_true() {
  case "$(semantic_git_config "$1" "$2")" in
    true | yes | on | 1) return 0 ;;
    *) return 1 ;;
  esac
}

# semantic_git_description_in <file> <type>: the text after the name in [types].
semantic_git_description_in() {
  semantic_git_section_of "$1" types | awk -v t="$2" '
    $1 == t { $1 = ""; sub(/^[[:space:]]+/, ""); print; exit }'
}

# One-line description of a commit type, from the repository's [types].
semantic_git_type_description() {
  semantic_git_description_in "$(semantic_git_config_file)" "$1"
}

# What a ticket looks like at the start of a branch name: ABC-123, as in Jira and
# Linear. Built in on purpose: there is no pattern for anyone to define.
SEMANTIC_GIT_TICKET_PATTERN='^[A-Z][A-Z0-9]*-[0-9]+'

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
  .semantic-git.json   The commit types you allow and the bots to skip.
USAGE
}

# Prints the current branch name, or nothing when HEAD is detached.
semantic_git_branch() {
  git symbolic-ref --short HEAD 2>/dev/null || true
}

# Prints the ticket (e.g. ABC-123) at the start of the given branch, if any.
semantic_git_ticket() {
  printf '%s\n' "$1" | grep -E -o "$SEMANTIC_GIT_TICKET_PATTERN" | head -n 1 || true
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
    echo "  rename the branch (e.g. ABC-123/short-description) or relax .semantic-git.json" >&2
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
