// semantic-git releases itself with its own semantic-release integration: the
// release of each commit comes from the types in .semantic-git.json, and the notes
// use their descriptions. scripts/release.sh runs it on every push to main.
"use strict";
const semanticGit = require("./lib/integrations/semantic-release");

module.exports = {
  branches: ["main"],
  plugins: [
    semanticGit.commitAnalyzer,
    semanticGit.releaseNotesGenerator,
    // Publishes to npm with trusted publishing (OIDC): no token.
    "@semantic-release/npm",
    // The GitHub Release, without comments or labels on issues and pull requests.
    ["@semantic-release/github", { successComment: false, failComment: false, releasedLabels: false }],
  ],
};
