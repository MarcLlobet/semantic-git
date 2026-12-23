// A shareable configuration for commitlint, from .semantic-git.json:
//
//   // commitlint.config.js
//   module.exports = require("semantic-git/commitlint");
//
// (commitlint adds "commitlint-config-" to names in "extends", so require it.)
//
// Only the types in your file pass, as with the commit hook of semantic-git.
"use strict";
const { readConfig } = require("../config");

const { types } = readConfig();

module.exports = {
  // How semantic-git reads a message: type(scope)!: description. commitlint's own
  // parser has no "!", and conventional-changelog-conventionalcommits isn't needed.
  parserPreset: {
    parserOpts: {
      headerPattern: /^(\w*)(?:\(([^)]*)\))?!?: (.*)$/,
      breakingHeaderPattern: /^(\w*)(?:\(([^)]*)\))?!: (.*)$/,
      headerCorrespondence: ["type", "scope", "subject"],
      noteKeywords: ["BREAKING CHANGE", "BREAKING-CHANGE"],
    },
  },
  rules: {
    "type-enum": [2, "always", types.map(({ type }) => type)],
    "type-empty": [2, "never"],
    "type-case": [2, "always", "lower-case"],
    "subject-empty": [2, "never"],
  },
};
