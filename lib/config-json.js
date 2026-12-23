// Converts .semantic-git.json to the text format the bash code reads:
//
//   node lib/config-json.js <file>
//
// Used only when jq isn't there: both give the same output (tests/unit/json.bats).
"use strict";
const { readConfig } = require("./config");

let config;
try {
  config = readConfig(process.argv[2]);
} catch (error) {
  process.stderr.write(`✖ ${error.message.replace(/^semantic-git: /, "")}\n`);
  process.exit(1);
}

const lines = [
  "[types]",
  ...config.types.map(({ type, description }) => `${type}  ${description}`.trimEnd()),
  "[release]",
  ...config.types.map(({ type, release }) => `${type} = ${release}`),
  "[skip]",
  ...config.skip,
  "[ticket]",
  ...(config.ticket.required ? ["required = true"] : []),
];
process.stdout.write(lines.join("\n") + "\n");
