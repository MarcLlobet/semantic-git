---
title: Configuration
---

# Configuration

Everything lives in one plain-text file at the root of your repo, `.semantic-git`.
Commit it, so the whole team (and CI) shares the same rules. semantic-git has no
types of its own: **what the file lists is all there is**. Without the file, or
with an empty list, there are no commands and no commit passes.

Start with the [starter configuration](starter.md):

```sh
npx git-semantic init
```

It allows `feat` and `fix`, and lists the types teams often use as comments. Remove
the `#` to switch one on, or write your own:

```ini
[types]
# The commit types you allow: a name, then a description. Only these pass,
# and each one gives you a command: "feat" is `git feat`.
# Add, edit or delete lines, then run `git semantic setup`.
feat      A new feature
fix       A bug fix

# More that teams often use. Remove the # to allow one, or write your own.
# perf      A performance improvement
# refactor  A change that neither fixes a bug nor adds a feature
# docs      Documentation only
# style     Formatting, with no change in behavior
# test      Adding or fixing tests
# build     Build system or dependency changes
# ci        CI configuration
# chore     Maintenance that changes neither source nor tests

[skip]
# Bots that write their own commit messages. Their commits are not checked.
dependabot
```

## The file format

- `[sections]`, then a plain list, one entry per line.
- `#` starts a comment, on its own line or after a space at the end of a line.
- Everything is plain text. There are no patterns to write.
- Section names aren't case-sensitive. Every section is optional, and `git semantic
  config` shows what ends up in effect.

## `[types]`

The commit types you allow. **What you list is exactly what is allowed.** Each line
is a name, then an optional description:

```ini
[types]
feat      A new feature
fix       A bug fix
feed      Changes to the content feed
```

One type is enough. An empty `[types]`, or none at all, allows nothing: there are
no commands, and every commit is stopped until you list one.

Some other types teams use: `security`, `hotfix`, `revert`, `wip`, `i18n`, or the
[Keep a Changelog](https://keepachangelog.com/) ones (`added`, `changed`,
`deprecated`, `removed`, `fixed`).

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
never committed (see [how they get generated](usage.md#how-the-commands-get-generated)).
Run `git semantic setup` after changing the list; put it in your `prepare` script so
it runs on every `npm install`. A type you drop loses its command. Your own aliases
are never overwritten. CI doesn't need the commands: the checks read the file
directly.

## `[skip]`

Bots write their own commit messages, so their commits aren't checked. List them,
one per line (`git semantic init` lists dependabot):

```ini
[skip]
dependabot
renovate
```

An entry matches the start of the commit author's name (`dependabot` covers
`dependabot[bot]`), or the start of the message, for tools that commit as you. In the
GitHub Action, the pull request's author counts for its title too.

`[skip]` is optional: leave it empty or delete it, and nobody is skipped. To skip a
single pull request, put [`[skip]` in its title](guide/ci.md#skip-one-pull-request). Merge commits, reverts and `fixup!` / `squash!` commits made by
git itself always pass, so you don't list them.

## Tickets

There is nothing to configure. When a branch starts with a ticket key such as
`ABC-123` (Jira and Linear style), `git <type>` copies it into the commit:
`fix(ABC-123): …`. On any other branch you get `fix: …`. Branch names are only read,
never checked.

If your team wants every commit to carry a ticket, add this to the file. Commits
without one are then rejected:

```ini
[ticket]
required = true
```
