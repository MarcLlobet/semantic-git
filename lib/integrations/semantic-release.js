// A shareable configuration for semantic-release, from .semantic-git.json:
//
//   // .releaserc.json
//   { "extends": "semantic-git/semantic-release" }
//
// Each type's "release" becomes a release rule, and its "description" the heading
// of its section in the release notes. Types without a release are left out of
// the notes. The parts are exported too, to build your own list of plugins.
"use strict";
const { readConfig } = require("../config");

const { types } = readConfig();

// Release rules are checked before semantic-release's defaults, and the defaults
// only apply when no rule matches: so breaking changes need their own rule.
const releaseRules = [
  { breaking: true, release: "major" },
  ...types.map(({ type, release }) => ({ type, release: release === "none" ? false : release })),
];

// conventional-changelog-conventionalcommits reads "effect" since version 10,
// and "hidden" before.
const presetConfig = {
  types: types.map(({ type, description, release }) => ({
    type,
    section: description || type,
    hidden: release === "none",
    effect: release === "none" ? "hidden" : "bump",
  })),
};

const commitAnalyzer = [
  "@semantic-release/commit-analyzer",
  { preset: "conventionalcommits", releaseRules },
];
const releaseNotesGenerator = [
  "@semantic-release/release-notes-generator",
  { preset: "conventionalcommits", presetConfig },
];

module.exports = {
  // semantic-release's own default plugins, with the first two set up from your types
  plugins: [commitAnalyzer, releaseNotesGenerator, "@semantic-release/npm", "@semantic-release/github"],
  releaseRules,
  presetConfig,
  commitAnalyzer,
  releaseNotesGenerator,
};
