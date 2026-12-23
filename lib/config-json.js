// Converts .semantic-git.json to the text format the bash code reads:
//
//   node lib/config-json.js <file>
//
// Used only when jq isn't there: both give the same output (tests/unit/json.bats).
"use strict";
const fs = require("fs");

const file = process.argv[2];
let config;
try {
  config = JSON.parse(fs.readFileSync(file, "utf8"));
} catch (error) {
  process.stderr.write(`✖ ${file} is not valid JSON: ${error.message}\n`);
  process.exit(1);
}

const entries = Object.entries(config.types || {});
const description = (value) =>
  typeof value === "string" ? value : (value && value.description) || "";
const release = (value) => (value && typeof value === "object" && value.release) || "none";

const lines = [
  "[types]",
  ...entries.map(([name, value]) => `${name}  ${description(value)}`.trimEnd()),
  "[release]",
  ...entries.map(([name, value]) => `${name} = ${release(value)}`),
  "[skip]",
  ...(config.skip || []),
  "[ticket]",
  ...(config.ticket && config.ticket.required === true ? ["required = true"] : []),
];
process.stdout.write(lines.join("\n") + "\n");
