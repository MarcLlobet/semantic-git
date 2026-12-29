---
title: Use it with semantic-release
---

# Use it with semantic-release

**You'll get:** versions and release notes that follow your types.

[semantic-release](https://semantic-release.gitbook.io/) publishes a release on
every merge to `main`: it picks the version from the commits, writes the notes, tags
and publishes. semantic-git gives it your types.

## Steps

1. Install it with the preset that reads Conventional Commits:

   ```sh
   npm install --save-dev semantic-release conventional-changelog-conventionalcommits@9
   ```

2. Point its config at semantic-git:

   ```json
   // .releaserc.json
   { "extends": "semantic-git/semantic-release" }
   ```

That's semantic-release's usual setup (npm and GitHub releases), with the version and
the notes coming from your types.

## What you'll see

With these types:

```json
"feat": { "description": "Features", "release": "minor" },
"fix": { "description": "Bug fixes", "release": "patch" },
"feed": { "description": "Feed", "release": "minor" },
"docs": { "description": "Documentation" }
```

| Commits since 1.4.2 | Release |
| --- | --- |
| `fix: handle null` | 1.4.3 |
| `fix: …` and `feat: dark mode` | 1.5.0 |
| `feed: add rss` | 1.5.0: your own type, with its own release |
| `docs: explain install` | none |
| `docs!: drop the old guide` | 2.0.0: breaking |

And the notes:

```md
## 1.5.0

### Features

* dark mode

### Bug fixes

* **ABC-123:** handle null
```

The section titles are your descriptions. Types with no release are left out.

## Your own list of plugins

To publish somewhere else, use the two parts that read your types and add your own
plugins:

```js
// release.config.js
const semanticGit = require("semantic-git/semantic-release");

module.exports = {
  plugins: [
    semanticGit.commitAnalyzer,
    semanticGit.releaseNotesGenerator,
    "@semantic-release/github",
  ],
};
```

`semanticGit.releaseRules` and `semanticGit.presetConfig` are there too, for the
options of plugins you configure yourself.

Next: [release-please](./release-please.md).
