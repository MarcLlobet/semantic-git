// Reads .semantic-git.json, for the integrations with release tools and for
// lib/config-json.js. No dependencies: it runs inside other tools' processes.
"use strict";
const fs = require("fs");
const path = require("path");

const LEVELS = ["none", "patch", "minor", "major"];
const FILE = ".semantic-git.json";

// readConfig(file?) -> { types: [{ type, description, release }], skip, ticket }
// The file defaults to .semantic-git.json in the current directory, which is the
// root of the repository when a release tool runs.
function readConfig(file = path.join(process.cwd(), FILE)) {
  let text;
  try {
    text = fs.readFileSync(file, "utf8");
  } catch {
    throw new Error(`semantic-git: no ${FILE} in ${path.dirname(file)}. Run: git semantic init`);
  }
  let config;
  try {
    config = JSON.parse(text);
  } catch (error) {
    throw new Error(`semantic-git: ${file} is not valid JSON: ${error.message}`);
  }
  const types = Object.entries(config.types || {}).map(([type, value]) => {
    const object = value && typeof value === "object" ? value : {};
    const release = LEVELS.includes(object.release) ? object.release : "none";
    const description = typeof value === "string" ? value : object.description || "";
    return { type, description, release };
  });
  return {
    types,
    skip: Array.isArray(config.skip) ? config.skip : [],
    ticket: { required: Boolean(config.ticket && config.ticket.required === true) },
  };
}

module.exports = { readConfig, LEVELS };
