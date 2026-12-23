#!/usr/bin/env bats
# release-please reads release-please-config.json, and lib/integrations/
# release-please.js writes its changelog-sections from .semantic-git.json.
# release-please itself needs GitHub to open its pull request, so these tests run
# the parts of it that decide: its config schema, its changelog notes and its
# versioning, on the commits of the project.

load helper

setup() {
  make_project release-please
  printf '%s\n' '{ "release-type": "node", "packages": { ".": {} } }' >release-please-config.json
}

write_sections() { node node_modules/semantic-git/lib/integrations/release-please.js; }

# notes_and_version: release-please's changelog and next version for the commits
# since v1.4.2, with the config's changelog-sections
notes_and_version() {
  node -e '
    const rp = "release-please/build/src";
    const { parseConventionalCommits } = require(`${rp}/commit`);
    const { DefaultChangelogNotes } = require(`${rp}/changelog-notes/default`);
    const { DefaultVersioningStrategy } = require(`${rp}/versioning-strategies/default`);
    const { Version } = require(`${rp}/version`);
    const { execSync } = require("child_process");
    const log = execSync("git log --format=%H%x00%B%x01 v1.4.2..HEAD").toString();
    const commits = log.split("\x01").map((e) => e.trim()).filter(Boolean)
      .map((e) => { const [sha, message] = e.split("\x00"); return { sha, message, files: [] }; });
    const parsed = parseConventionalCommits(commits);
    const config = require("./release-please-config.json");
    const version = new DefaultVersioningStrategy({}).bump(Version.parse("1.4.2"), parsed);
    new DefaultChangelogNotes()
      .buildNotes(parsed, { version: version.toString(), owner: "o", repository: "r",
        changelogSections: config["changelog-sections"] })
      .then((notes) => console.log(`version ${version}\n${notes}`));
  '
}

@test "release-please: the sections are written into its config, and the rest is kept" {
  run write_sections
  [ "$status" -eq 0 ]
  [[ "$output" == *"wrote the changelog-sections of release-please-config.json"* ]] || false
  [ "$(jq -r '."release-type"' release-please-config.json)" = node ]
  [ "$(jq -c '."changelog-sections"[0]' release-please-config.json)" = '{"type":"feat","section":"Features","hidden":false}' ]
  [ "$(jq -c '."changelog-sections"[3]' release-please-config.json)" = '{"type":"docs","section":"Documentation","hidden":true}' ]
}

@test "release-please: the config is valid for release-please's own schema" {
  write_sections
  run node -e '
    const Ajv = require(process.env.REPO_ROOT + "/node_modules/ajv");
    const schema = require("release-please/schemas/config.json");
    const ajv = new Ajv({ strict: false, allErrors: true });
    const ok = ajv.validate(schema, require("./release-please-config.json"));
    if (!ok) { console.error(ajv.errorsText()); process.exit(1); }
  '
  [ "$status" -eq 0 ]
}

@test "release-please: the notes use the descriptions, without the types with no release" {
  write_sections
  c "feat: dark mode"
  c "fix(ABC-123): handle null"
  c "docs: explain install"
  run notes_and_version
  [ "$status" -eq 0 ]
  [[ "$output" == *"version 1.5.0"* ]] || false
  [[ "$output" == *"### Features"* ]] || false
  [[ "$output" == *"### Bug fixes"* ]] || false
  [[ "$output" == *"ABC-123"* ]] || false
  [[ "$output" != *"explain install"* ]] || false
}

@test "release-please: its version is its own: a type of your own is a patch" {
  write_sections
  c "feed: add rss"
  run notes_and_version
  [[ "$output" == *"version 1.4.3"* ]] || false
  [[ "$output" == *"### Feed"* ]] || false
  c "fix!: drop node 18"
  run notes_and_version
  [[ "$output" == *"version 2.0.0"* ]] || false
}

@test "release-please: without .semantic-git.json, the script says what to do" {
  rm .semantic-git.json
  run write_sections
  [ "$status" -eq 1 ]
  [[ "$output" == *"no .semantic-git.json"*"git semantic init"* ]] || false
}
