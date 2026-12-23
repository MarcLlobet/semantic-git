# shellcheck shell=bash
# The release a pull request calls for, for the summary of the GitHub Action. Each
# type says in the config which release it calls for ("release": none, patch, minor
# or major), and a breaking change (feat!: …, or a BREAKING CHANGE footer) is major.
# Publishing is left to the release tools: see lib/integrations.

SEMANTIC_RELEASE_LEVELS="none patch minor major"

# semantic_release_rank <level>: 0 to 3. Anything unknown counts as none.
semantic_release_rank() {
  case "$1" in
    patch) echo 1 ;;
    minor) echo 2 ;;
    major) echo 3 ;;
    *) echo 0 ;;
  esac
}

semantic_release_name() {
  case "$1" in
    1) echo patch ;;
    2) echo minor ;;
    3) echo major ;;
    *) echo none ;;
  esac
}

# The release a type calls for, from the config.
semantic_release_of_type() {
  local level
  level="$(semantic_git_config "release.$1" none)"
  case " $SEMANTIC_RELEASE_LEVELS " in
    *" $level "*) echo "$level" ;;
    *) echo none ;;
  esac
}

# semantic_release_entry <subject> <body> <sha>: "level<TAB>type<TAB>scope<TAB>
# description<TAB>sha" for a commit of an allowed type; nothing for the others.
semantic_release_entry() {
  local regex='^([a-z][a-z0-9]*)(\(([^)]*)\))?(!)?: (.+)$' type scope bang desc level
  [[ $1 =~ $regex ]] || return 0
  type="${BASH_REMATCH[1]}"
  scope="${BASH_REMATCH[3]}"
  bang="${BASH_REMATCH[4]}"
  desc="${BASH_REMATCH[5]}"
  semantic_git_types | grep -qx -- "$type" || return 0
  level="$(semantic_release_of_type "$type")"
  if [ -n "$bang" ] || printf '%s\n' "$2" | grep -qE '^BREAKING[ -]CHANGE: '; then
    level=major
  fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$level" "$type" "$scope" "$desc" "$3"
}

# semantic_release_entries <range>: one entry per commit of the range.
semantic_release_entries() {
  local range="$1" sha
  git rev-list --no-merges --reverse "$range" 2>/dev/null | while IFS= read -r sha; do
    [ -n "$sha" ] || continue
    semantic_release_entry "$(git log -1 --format=%s "$sha")" "$(git log -1 --format=%b "$sha")" "$sha"
  done
}

# semantic_release_level_of <entries>: the highest level among them.
semantic_release_level_of() {
  local max=0 level rank
  while IFS=$'\t' read -r level _; do
    [ -n "$level" ] || continue
    rank="$(semantic_release_rank "$level")"
    [ "$rank" -le "$max" ] || max="$rank"
  done <<<"$1"
  semantic_release_name "$max"
}

# semantic_release_level <range> [<subject>]: the release a range calls for. The
# subject is a message that isn't a commit yet, such as a pull request title.
semantic_release_level() {
  local entries
  entries="$(semantic_release_entries "$1")"
  if [ -n "${2:-}" ]; then
    entries="$entries
$(semantic_release_entry "$2" "" "")"
  fi
  semantic_release_level_of "$entries"
}
