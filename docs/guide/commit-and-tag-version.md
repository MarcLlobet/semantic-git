---
title: Use it with commit-and-tag-version
---

# Use it with commit-and-tag-version

**You'll get:** a `CHANGELOG.md` whose sections come from your types.

[commit-and-tag-version](https://github.com/absolute-version/commit-and-tag-version)
bumps the version, writes `CHANGELOG.md` and tags, on your machine, when you run it.
semantic-git gives it the sections of the changelog.

## Steps

1. Install it:

   ```sh
   npm install --save-dev commit-and-tag-version
   ```

2. Point its config at semantic-git:

   ```js
   // .versionrc.js
   module.exports = require("semantic-git/conventional-changelog");
   ```

3. Release as usual:

   ```sh
   npx commit-and-tag-version
   ```

## What you'll see

`CHANGELOG.md` follows your types: your descriptions as section titles, and types
with no release hidden. Other tools of the conventional-changelog family read the
same `types` option.

The version has its own rules: `feat` is minor, a breaking change is major, and any
other type that makes a release is patch. If you need each type's own release, use
[semantic-release](./semantic-release.md).

Next: [commitlint](./commitlint.md).
