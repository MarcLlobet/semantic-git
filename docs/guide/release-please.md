---
title: Use it with release-please
---

# Use it with release-please

**You'll get:** the sections of release-please's changelog, taken from your types.

[release-please](https://github.com/googleapis/release-please) keeps a pull request
open with the next version and its changelog, and releases when you merge it. It
reads `release-please-config.json`, so semantic-git writes your types into it.

## Steps

1. With release-please already set up, write the sections of its changelog from your
   types:

   ```sh
   node node_modules/semantic-git/lib/integrations/release-please.js
   ```

2. Commit `release-please-config.json`. Run the command again when you change your
   types.

## What you'll see

```text
✔ wrote the changelog-sections of release-please-config.json from .semantic-git.json
```

It adds `changelog-sections` and keeps everything else in the file:

```json
{
  "release-type": "node",
  "packages": { ".": {} },
  "changelog-sections": [
    { "type": "feat", "section": "Features", "hidden": false },
    { "type": "fix", "section": "Bug fixes", "hidden": false },
    { "type": "docs", "section": "Documentation", "hidden": true }
  ]
}
```

## What it takes, and what it doesn't

The changelog follows your types: your descriptions as section titles, and types
with no release hidden.

The version doesn't: release-please has its own rules. `feat` is minor, a breaking
change is major, and any other type, even one you marked `minor`, is patch. If you
need each type's own release, use [semantic-release](./semantic-release.md).

Next: [commit-and-tag-version](./commit-and-tag-version.md).
