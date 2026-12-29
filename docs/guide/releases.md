---
title: Set the release level
---

# Set the release level

**You'll get:** each type with its release, for your release tool to read.

## Steps

1. Give each type a `release` (`none`, `patch`, `minor` or `major`). The
   `description` is the title of its section of the changelog:

   ```json
   "feat": { "description": "Features", "release": "minor" },
   "fix": { "description": "Bug fixes", "release": "patch" },
   "docs": { "description": "Documentation" }
   ```

## What you'll see

Each type says which release its commits call for:

| `release`         | A commit of this type…                   | From 1.4.2 |
| ----------------- | ---------------------------------------- | ---------- |
| `none` (default)  | doesn't make a release                   | —          |
| `patch`           | makes a patch release                    | 1.4.3      |
| `minor`           | makes a minor release                    | 1.5.0      |
| `major`           | makes a major release                    | 2.0.0      |

The highest one among the commits wins. A breaking change is always major, whatever
its type: `feat!: …`, or a `BREAKING CHANGE:` footer.

## Who publishes

semantic-git doesn't publish releases: tools that do it well already exist. They
read the same `.semantic-git.json`, so your types, their releases and their sections
are written once:

| Tool | What it takes from your types | Set up |
| --- | --- | --- |
| [semantic-release](./semantic-release.md) | The release of each type, and the sections of the notes | One line |
| [release-please](./release-please.md) | The sections of the changelog | One command |
| [commit-and-tag-version](./commit-and-tag-version.md) | The sections of the changelog | One line |
| [commitlint](./commitlint.md) | The list of types, to check messages | One line |

Only semantic-release can give each type its own release. release-please and
commit-and-tag-version have fixed rules: `feat` is minor, a breaking change is major,
and every other type is patch.

Each of these is tested in semantic-git's CI with the real tool, on a real
repository.

Next: [semantic-release](./semantic-release.md).
