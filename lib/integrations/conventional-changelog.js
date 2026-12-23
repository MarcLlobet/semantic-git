// The "types" of conventional-changelog, from .semantic-git.json: what
// commit-and-tag-version and conventional-changelog read to pick the sections of
// a changelog. (For release-please, see release-please.js.)
//
//   // .versionrc.js (commit-and-tag-version)
//   module.exports = require("semantic-git/conventional-changelog");
//
// The heading of each section is the type's description. Types without a release
// are hidden. These tools pick versions on their own: feat is minor, a breaking
// change is major, and the rest is patch, whatever "release" says.
"use strict";
const { readConfig } = require("../config");

const { types: list } = readConfig();

const types = list.map(({ type, description, release }) => ({
  type,
  section: description || type,
  hidden: release === "none",
}));

module.exports = { types };
