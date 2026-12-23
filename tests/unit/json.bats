#!/usr/bin/env bats
# .semantic-git.json, the config format that `git semantic init` writes.

source "$BATS_TEST_DIRNAME/../test_helper.bash"

setup() {
  setup_repo
  rm .semantic-git
}

json() { printf '%s\n' "$1" >.semantic-git.json; }

@test "json: types, descriptions, skip and ticket are read" {
  json '{"types":{"feat":{"description":"A new feature"},"feed":{}},"skip":["renovate"],"ticket":{"required":true}}'
  run git semantic config
  echo "$output" | grep -q '^types: *feat feed$'
  echo "$output" | grep -q '^skip: *renovate$'
  echo "$output" | grep -q '^ticket.required: true$'
  run git semantic types
  [[ "$output" == *"feat "*"A new feature"* ]] || false
}

@test "json: a description can be written as a plain string" {
  json '{"types":{"feed":"Changes to the content feed"}}'
  run git semantic types
  [[ "$output" == *"feed"*"Changes to the content feed"* ]] || false
}

@test "json: only the listed types pass, and an empty list allows nothing" {
  json '{"types":{"feat":{}}}'
  echo "feat: x" >msg
  run git semantic check-message msg
  [ "$status" -eq 0 ]
  echo "fix: x" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  json '{"types":{}}'
  echo "feat: x" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
}

@test "json: wins over the text format when both are there" {
  printf '[types]\nchore\n' >.semantic-git
  json '{"types":{"feat":{}}}'
  run git semantic types
  [ "$(echo "$output" | tr -d ' ')" = "feat" ]
}

@test "json: invalid JSON says so, and allows nothing" {
  json '{"types": {"feat": {}'
  echo "feat: x" >msg
  run git semantic check-message msg
  [ "$status" -eq 1 ]
  [[ "$output" == *"is not valid JSON"* ]] || false
}

@test "json: a change is read right away, even within the same second" {
  json '{"types":{"feat":{}}}'
  run git semantic types
  [[ "$output" == "feat"* ]] || false
  json '{"types":{"fix":{}}}'
  run git semantic types
  [[ "$output" == "fix"* ]] || false
}

@test "json: jq and node give the same result" {
  json '{"types":{"feat":{"description":"A new feature","release":"minor"},"feed":"Feed","docs":{}},"skip":["dependabot","renovate"],"ticket":{"required":true}}'
  with_jq="$(bash -c "source '$REPO_ROOT/lib/semantic-git.sh'; semantic_git_json_to_text .semantic-git.json")"
  with_node="$(node "$REPO_ROOT/lib/config-json.js" .semantic-git.json)"
  [ "$with_jq" = "$with_node" ]
  [[ "$with_jq" == *"feat = minor"* ]] || false
  [[ "$with_jq" == *"docs = none"* ]] || false
}

@test "json: init converts the text format, and keeps types, descriptions, skip and ticket" {
  printf '[types]\nfeat  A new feature\nfeed\n[skip]\nrenovate\n[ticket]\nrequired = true\n' >.semantic-git
  run git semantic init
  [ "$status" -eq 0 ]
  [[ "$output" == *"converted .semantic-git to .semantic-git.json"* ]] || false
  [ ! -e .semantic-git ]
  [ "$(jq -r '.types | keys_unsorted | join(" ")' .semantic-git.json)" = "feat feed" ]
  [ "$(jq -r '.types.feat.description' .semantic-git.json)" = "A new feature" ]
  [ "$(jq -r '.skip[0]' .semantic-git.json)" = "renovate" ]
  [ "$(jq -r '.ticket.required' .semantic-git.json)" = "true" ]
  node "$REPO_ROOT/tests/validate-config.js" .semantic-git.json
}

@test "json: the shipped config is valid for the schema, and so are its examples" {
  node "$REPO_ROOT/tests/validate-config.js" "$REPO_ROOT/config/default.semantic-git.json"
  json '{"types":{"feed":"Feed","docs":{"release":"none"}},"skip":["renovate"],"ticket":{"required":true}}'
  node "$REPO_ROOT/tests/validate-config.js" .semantic-git.json
}

@test "json: the schema rejects a wrong release, a type that isn't one word and unknown keys" {
  for bad in '{"types":{"feat":{"release":"big"}}}' '{"types":{"Build-Docs":{}}}' '{"typos":{}}'; do
    json "$bad"
    run node "$REPO_ROOT/tests/validate-config.js" .semantic-git.json
    [ "$status" -eq 1 ]
  done
}
