---
title: commit-and-tag-version
---

# commit-and-tag-version

[commit-and-tag-version](https://github.com/absolute-version/commit-and-tag-version)
bumps the version, writes `CHANGELOG.md` and tags, on your machine, when you run it.
semantic-git gives it the sections of the changelog.

## Set it up

```sh
npm install --save-dev commit-and-tag-version
```

```js
// .versionrc.js
module.exports = require("semantic-git/conventional-changelog");
```

Then release as usual:

```sh
npx commit-and-tag-version
```

## What it takes, and what it doesn't

`CHANGELOG.md` follows your types: your descriptions as section titles, and types
with no release hidden. Other tools of the conventional-changelog family read the
same `types` option.

The version has its own rules: `feat` is minor, a breaking change is major, and any
other type that makes a release is patch. If you need each type's own release, use
[semantic-release](./semantic-release.md).

Next: [commitlint](./commitlint.md).
