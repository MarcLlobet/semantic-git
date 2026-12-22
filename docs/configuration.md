---
title: Configuration
nav_order: 5
---

# Configuration

Run `git semantic init` to drop a `.semantic-git` file in your repo root, then
commit it so everyone shares the same rules. It uses regular `.gitconfig` syntax:

```ini
[ticket]
  pattern = ^[A-Z][A-Z0-9]*-[0-9]+   ; regex matched at the start of the branch name
  required = false                    ; demand a ticket in branches and commits

[commit]
  type = feat                         ; allowed types, one line each
  type = fix

[branch]
  exempt = main                       ; branches that are always fine
  pattern = ^(feature|bugfix)/[a-z0-9-]+$   ; swap the default branch rule for your own
```

| Key               | Default                     | What it does                                                 |
| ----------------- | --------------------------- | ------------------------------------------------------------ |
| `ticket.pattern`  | `^[A-Z][A-Z0-9]*-[0-9]+`    | Regex that finds the ticket at the start of the branch name. |
| `ticket.required` | `false`                     | `git <type>` and the checks fail when there's no ticket.     |
| `commit.type`     | the ten types in Usage      | Allowed commit types (repeat the key). Replaces the defaults. |
| `type.<name>.description` | none                | Adds a [custom type](#custom-types) and describes it.        |
| `branch.exempt`   | `main`, `master`, `develop` | Branches `check-branch` always accepts (repeat the key).     |
| `branch.pattern`  | `<ticket>[_/]kebab-case`    | Replaces the default branch rule.                            |

Two small things: backslashes in values need doubling (`\\.`), like in any git
config file, and `SEMANTIC_GIT_TICKET_PATTERN` in your environment beats
`ticket.pattern`. Not sure what's active? Run `git semantic config`.

## Custom types

Need a tag of your own, like `feed`? Declare it once in `.semantic-git`:

```ini
[type "feed"]
  description = Changes to the content feed
```

That one declaration is used everywhere:

| Where                   | What happens                                                              |
| ----------------------- | ------------------------------------------------------------------------- |
| `git semantic check`, the hook, the GitHub Action | `feed: …` is allowed, anything not declared is rejected. |
| `git semantic sync` (or `setup`) | You get a `git feed` command, with the description in `git feed -h`. |
| `git semantic types`    | Lists every allowed type and its description.                             |
| Anywhere, no setup      | `git semantic commit feed "message"` always works.                        |

Custom types **add** to the defaults. To restrict the list instead, set
`commit.type` (see above); declared types are added on top of it.

A type is one lowercase word (letters and digits). Release tools such as
commitlint and semantic-release parse the type that way, so `build-docs` or
`Build Docs` won't work: for "build docs" use `build(docs): …` or a one-word
type of your own. A type can't be named like a git command (`merge`, `log`, …),
because git always runs its own command first. It stays allowed, and you commit
with `git semantic commit merge`.

`git semantic sync` stores the commands as git aliases in this clone's
`.git/config`, so they're local to your machine, never committed, and removed
again when you drop a type. It never overwrites an alias you wrote yourself.

## Other trackers

The default pattern fits Jira and Linear keys (`ABC-123`). For GitHub issue
numbers, branches like `42-fix-login`:

```ini
[ticket]
  pattern = ^[0-9]+
```
