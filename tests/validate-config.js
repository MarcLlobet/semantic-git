// Validates a config file against schema.json: node tests/validate-config.js <file>
"use strict";
const Ajv = require("ajv");
const fs = require("fs");
const path = require("path");

const schema = JSON.parse(fs.readFileSync(path.join(__dirname, "..", "schema.json"), "utf8"));
const ajv = new Ajv({ allErrors: true, strict: false });
const validate = ajv.compile(schema);
const config = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
if (!validate(config)) {
  console.error(ajv.errorsText(validate.errors));
  process.exit(1);
}
