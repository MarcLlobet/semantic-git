---
title: From commit to release
---

# From commit to release

A commit message written by semantic-git isn't only tidy. Every tool after it can
read it: your CI, your release, your changelog and your ticket tracker.

```mermaid
flowchart TD
  cmd["git feat<br>on ABC-123/login"]
  msg["feat(ABC-123): add login"]
  pr["Pull request<br>checked: a minor release"]
  rel["Release 1.5.0<br>changelog: add login"]
  trk["Ticket ABC-123<br>shows the commit"]
  cmd --> msg --> pr --> rel
  msg --> trk
```

Follow one change from start to end.

## 1. You commit

```sh
git switch -c ABC-123/login
git feat "add login"
```

```text
feat(ABC-123): add login
```

The type comes from your list, the ticket from the branch. You typed two words.

## 2. The pull request knows what it is

The [GitHub Action](./guide/ci.md) checks the commits and the title against the same
`.semantic-git.json`, and says what they add up to:

```text
This pull request calls for a minor release.
```

Reviewers see whether a change is a fix, a feature or something that breaks.

## 3. The release writes itself

Each type says which release it calls for, and what its section is called:

```json
"feat": { "description": "Features", "release": "minor" }
```

After merging, your release tool reads that same file.
[semantic-release](guide/semantic-release.md) publishes 1.5.0, with these notes:

```md
## 1.5.0

### Features

* add login (ABC-123)
```

No one has to decide the version or write the notes, and no one keeps a second list
of types for the release tool. release-please, commit-and-tag-version and commitlint
[read it too](guide/releases.md#who-publishes).

## 4. The ticket shows the work

The key is in every commit: `feat(ABC-123): …`. With their GitHub integrations,
Jira and Linear show those commits on the ticket, and so does a search:

```sh
git log --oneline --grep ABC-123
```

```text
3f2a91c feat(ABC-123): add login
8b07d44 fix(ABC-123): handle null
```

## The same file all along

Your machine, CI and the release read one committed file. Change a type there, and
it changes everywhere.

**Next:** [install it](./installation.md), or follow the [guide](./guide/first-commit.md).
