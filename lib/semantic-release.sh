# shellcheck shell=bash
# Releases: the version a set of commits calls for, and their changelog. Each type
# says in the config which release it calls for ("release": none, patch, minor or
# major), and a breaking change (feat!: …, or a BREAKING CHANGE footer) is major.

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

# The latest release tag, vX.Y.Z, if there is one.
semantic_release_last_tag() {
  git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*.[0-9]*' 2>/dev/null || true
}

# The commits since the latest release, or all of them.
semantic_release_default_range() {
  local tag
  tag="$(semantic_release_last_tag)"
  if [ -n "$tag" ]; then echo "$tag..HEAD"; else echo HEAD; fi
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

# semantic_release_entries [<range>]: one entry per commit of the range.
semantic_release_entries() {
  local range="${1:-$(semantic_release_default_range)}" sha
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

# semantic_release_bump <version> <level>: 1.4.2 minor -> 1.5.0
semantic_release_bump() {
  local major minor patch
  IFS=. read -r major minor patch <<<"${1%%[-+]*}"
  major="${major:-0}" minor="${minor:-0}" patch="${patch:-0}"
  case "$2" in
    major) echo "$((major + 1)).0.0" ;;
    minor) echo "$major.$((minor + 1)).0" ;;
    patch) echo "$major.$minor.$((patch + 1))" ;;
    *) echo "$major.$minor.$patch" ;;
  esac
}

# git semantic level [<range>] [--subject <text>]: the release a range calls for.
# --subject adds a message that isn't a commit yet, such as a pull request title.
semantic_release_level_cmd() {
  local range="" extra="" entries
  while [ $# -gt 0 ]; do
    case "$1" in
      --subject)
        extra="${2:-}"
        shift 2
        ;;
      *)
        range="$1"
        shift
        ;;
    esac
  done
  entries="$(semantic_release_entries "$range")"
  [ -z "$extra" ] || entries="$entries"$'\n'"$(semantic_release_entry "$extra" "" "")"
  semantic_release_level_of "$entries"
}

# git semantic next [<range>]: the next version on stdout, the reasons on stderr.
# Nothing on stdout when no commit calls for a release.
semantic_release_next_cmd() {
  local range="${1:-}" tag current entries level next type count
  tag="$(semantic_release_last_tag)"
  current="${tag#v}"
  current="${current:-0.0.0}"
  entries="$(semantic_release_entries "$range")"
  level="$(semantic_release_level_of "$entries")"
  if [ "$level" = none ]; then
    echo "no release: no commit since ${tag:-the start} calls for one" >&2
    return 0
  fi
  next="$(semantic_release_bump "$current" "$level")"
  echo "$next"
  echo "$level release, from ${tag:-nothing released}:" >&2
  for type in $(semantic_git_types); do
    count="$(printf '%s\n' "$entries" | awk -F'\t' -v t="$type" '$2 == t' | wc -l | tr -d ' ')"
    [ "$count" -eq 0 ] || printf '  %-6s %-10s %s commit(s)\n' "$(semantic_release_of_type "$type")" "$type" "$count" >&2
  done
  if printf '%s\n' "$entries" | grep -q '^major'; then
    echo "  a breaking change makes it major" >&2
  fi
}

# git semantic changelog [<range>]: the commits of a release in Markdown, grouped
# by type in the order of the config, with the type's description as heading.
semantic_release_changelog_cmd() {
  local range="${1:-}" entries version type desc lines
  entries="$(semantic_release_entries "$range")"
  version="$(semantic_release_next_cmd "$range" 2>/dev/null)"
  printf '## %s (%s)\n' "${version:-Unreleased}" "$(date +%Y-%m-%d)"
  if [ -z "$entries" ]; then
    printf '\nNo changes.\n'
    return 0
  fi
  if printf '%s\n' "$entries" | awk -F'\t' '$1 == "major"' | grep -q .; then
    printf '\n### Breaking changes\n\n'
    printf '%s\n' "$entries" | awk -F'\t' '$1 == "major" { s = ($3 != "") ? " (" $3 ")" : ""; printf "- %s%s (%s)\n", $4, s, substr($5, 1, 7) }'
  fi
  for type in $(semantic_git_types); do
    lines="$(printf '%s\n' "$entries" | awk -F'\t' -v t="$type" '$2 == t { s = ($3 != "") ? " (" $3 ")" : ""; printf "- %s%s (%s)\n", $4, s, substr($5, 1, 7) }')"
    [ -n "$lines" ] || continue
    desc="$(semantic_git_type_description "$type")"
    printf '\n### %s\n\n%s\n' "${desc:-$type}" "$lines"
  done
}
