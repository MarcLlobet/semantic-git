---
title: Configuration
nav_order: 5
---

# Configuration

Everything lives in one plain-text file at the root of your repo, `.semantic-git`.
Commit it, so the whole team (and CI) shares the same rules. Create a documented
one with:

```sh
git semantic init
```

The file it writes is ready to use: the standard types are on, and more are
waiting as comments, grouped by standard (Conventional Commits, extras, Keep a
Changelog) and by what a release tool usually does with them (`minor`, `patch`,
`none`). Uncomment what you want, then run `git semantic sync` to get a
`git <type>` command for each. A trimmed version looks like this:

```ini
[ticket]
# How to spot a ticket at the start of a branch name (a regular expression).
pattern  = ^[A-Z][A-Z0-9]*-[0-9]+
# Reject commits and branches that have no ticket?
required = false

[types]
# The commit types you allow: a name, then an optional description.
feat      A new feature
fix       A bug fix
feed      Changes to the content feed

[skip]
# Branches that are never checked (shell-style patterns, one per line).
main
develop
release/*
dependabot/*
```

## The file format

- `[sections]`, then either `key = value` lines or a plain list, one entry per line.
- `#` starts a comment, on its own line or after a space at the end of a line.
- Values are taken literally. A regular expression needs no escaping: write
  `^[A-Z]+\.[0-9]+`, not `\\.`.
- Section names aren't case-sensitive. Every section is optional, and `git semantic
  config` shows what ends up in effect.

## `[ticket]`

| Key        | Default                  | What it does                                                  |
| ---------- | ------------------------ | ------------------------------------------------------------- |
| `pattern`  | `^[A-Z][A-Z0-9]*-[0-9]+` | Regex that finds the ticket at the start of the branch name.  |
| `required` | `false`                  | `git <type>` and the checks fail when there's no ticket. Accepts `true`/`false`, `yes`/`no`, `on`/`off`, `1`/`0`. |

The default fits Jira and Linear keys (`ABC-123`). For GitHub issue numbers, with
branches like `42-fix-login`, use `pattern = ^[0-9]+`. The environment variable
`SEMANTIC_GIT_TICKET_PATTERN` beats the file.

## `[types]`

The commit types you allow. **What you list is exactly what is allowed.** Each line
is a name, then an optional description:

```ini
[types]
feat      A new feature
fix       A bug fix
feed      Changes to the content feed
```

Leave the section out and you get the ten defaults (`feat`, `fix`, `perf`,
`refactor`, `docs`, `style`, `test`, `build`, `ci`, `chore`). `git semantic init`
writes them out, with extra types commented, so you can trim the list or add
your own.

That one list is used everywhere:

| Where                                             | What happens                                                           |
| ------------------------------------------------- | ---------------------------------------------------------------------- |
| `git semantic check`, the hook, the GitHub Action | `feed: …` passes, anything not listed is rejected.                     |
| `git semantic sync` (or `setup`)                  | You get a `git feed` command, with the description in `git feed -h`.   |
| `git semantic types`                              | Lists every allowed type and its description.                          |
| Anywhere, no setup                                | `git semantic commit feed "message"` always works.                     |

A type is **one lowercase word** (letters and digits). Release tools such as
commitlint and semantic-release parse the type that way, so `build-docs` or
`Build Docs` is ignored with a warning. For "build docs" write `build(docs): …`,
or pick a one-word type of your own. A type can't be named like a git command
(`merge`, `log`, …), because git always runs its own command first. It stays
allowed, and you commit with `git semantic commit merge`.

`git semantic sync` stores the commands as git aliases in this clone's
`.git/config`, so they're local to your machine, never committed, and removed
again when you drop a type. It never overwrites an alias you wrote yourself. Put
`git semantic setup` in your `prepare` script to run it on every `npm install`.
CI doesn't need it: the checks read the file directly.

## `[skip]`

Branches that are never checked, one shell-style pattern per line: `main`,
`release/*`, `dependabot/*`. If you leave the section out, `main`, `master` and
`develop` are skipped.

## `[branch]`

By default a branch must look like `<ticket>/<kebab-case>` (for example
`ABC-123/fix-login`), unless it matches a `[skip]` pattern. To use your own rule
instead:

```ini
[branch]
pattern = ^(feature|bugfix)/[a-z0-9-]+$
```
