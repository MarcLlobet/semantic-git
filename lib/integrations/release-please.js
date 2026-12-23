// The "changelog-sections" of release-please, from .semantic-git.json.
// release-please reads a JSON file, which can't require this module, so this
// writes them into it:
//
//   node node_modules/semantic-git/lib/integrations/release-please.js
//
// It updates release-please-config.json (or the file given) and keeps the rest.
// Run it again after changing your types. The heading of each section is the
// type's description; types without a release are hidden. release-please picks
// the version on its own: feat is minor, a breaking change major, the rest patch.
"use strict";
const fs = require("fs");
const path = require("path");
const { readConfig } = require("../config");

function changelogSections() {
  return readConfig().types.map(({ type, description, release }) => ({
    type,
    section: description || type,
    hidden: release === "none",
  }));
}

function write(file = path.join(process.cwd(), "release-please-config.json")) {
  let config = {};
  if (fs.existsSync(file)) config = JSON.parse(fs.readFileSync(file, "utf8"));
  config["changelog-sections"] = changelogSections();
  fs.writeFileSync(file, JSON.stringify(config, null, 2) + "\n");
  return file;
}

module.exports = { changelogSections, write };

if (require.main === module) {
  try {
    const file = write(process.argv[2]);
    process.stdout.write(`✔ wrote the changelog-sections of ${path.basename(file)} from .semantic-git.json\n`);
  } catch (error) {
    process.stderr.write(`✖ ${error.message.replace(/^semantic-git: /, "")}\n`);
    process.exit(1);
  }
}
