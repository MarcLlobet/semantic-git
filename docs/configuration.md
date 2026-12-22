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
`none`). Uncomment what you want, then run `git semantic setup` to get a
`git <type>` command for each. A trimmed version looks like this:

```ini
[ticket]
# Regex that finds the ticket at the start of your branch name (ABC-123/fix-it).
pattern  = ^[A-Z][A-Z0-9]*-[0-9]+
# Reject commits that carry no ticket?
required = false

[types]
# The commit types you allow: a name, then an optional description.
feat      A new feature
fix       A bug fix
feed      Changes to the content feed

[skip]
# Commits that start with one of these pass every check (tools write them).
dependabot
Bump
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
| `required` | `false`                  | Commits without a ticket in the scope are rejected, and `git <type>` refuses to run on a branch with no ticket. Accepts `true`/`false`, `yes`/`no`, `on`/`off`, `1`/`0`. |

The branch name is only read, to get the ticket for the message. semantic-git
never checks branch names.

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

`git semantic init` copies [`config/default.semantic-git`](https://github.com/MarcLlobet/semantic-git/blob/main/config/default.semantic-git)
into your repo: the standard types are on, and more are waiting as comments for you
to uncomment. Trim the list or add your own. Without a `.semantic-git` (or for a
section you leave out), semantic-git reads that same shipped file.

That one list is used everywhere:

| Where                                             | What happens                                                           |
| ------------------------------------------------- | ---------------------------------------------------------------------- |
| `git semantic check`, the hook, the GitHub Action | `feed: …` passes, anything not listed is rejected.                     |
| `git semantic setup` (or `sync`)                  | You get a `git feed` command, with the description in `git feed -h`, and **only** commands for listed types. |
| `git semantic types`                              | Lists every allowed type and its description.                          |
| Anywhere, no setup                                | `git semantic commit feed "message"` always works.                     |

A type is **one lowercase word** (letters and digits). Release tools such as
commitlint and semantic-release parse the type that way, so `build-docs` or
`Build Docs` is ignored with a warning. For "build docs" write `build(docs): …`,
or pick a one-word type of your own. A type can't be named like a git command
(`merge`, `log`, …), because git always runs its own command first. It stays
allowed, and you commit with `git semantic commit merge`.

The commands are generated into `.git/semantic-git/bin`, local to your clone and
never committed (see [how they get generated](team.md#how-the-commands-get-generated)).
Run `git semantic setup` after changing the list; put it in your `prepare` script so
it runs on every `npm install`. A type you drop loses its command. Your own aliases
are never overwritten. CI doesn't need the commands: the checks read the file
directly.

## `[skip]`

Tools such as dependabot and renovate write their own commit messages. List the
start of those messages, one prefix per line, and commits that begin with it pass
every check: the type list and the ticket rule:

```ini
[skip]
dependabot
Bump
Update dependency
chore(deps)
```

A prefix is literal text, matched at the start of the subject: `Bump` skips
`Bump lodash from 4.17.20 to 4.17.21`, and `chore(deps)` skips
`chore(deps): update foo` but not `chore(deps-dev): …`. Merge commits, reverts and
`fixup!` / `squash!` commits made by git itself always pass, so you don't list them.

Many tools can be told which prefix to use, which is often easier than skipping:
this repository sets `commit-message.prefix` in its `dependabot.yml`, so its bot
commits already read `ci: bump …` and `build: bump …`.
