---
title: Configuration
---

# Configuration

Everything lives in one file at the root of your repo, `.semantic-git.json`. Commit
it, so the whole team and CI share the same rules. semantic-git has no types of its
own: **what the file lists is all there is**. Without the file, or with an empty
list, there are no commands and no commit passes.

The [starter configuration](starter.md) writes this one:

```json
{
  "$schema": "https://marcllobet.github.io/semantic-git/schema.json",
  "types": {
    "feat": { "description": "Features", "release": "minor" },
    "fix": { "description": "Bug fixes", "release": "patch" }
  },
  "skip": ["dependabot"]
}
```

The `$schema` line gives you completion and checks in your editor: it suggests the
types teams often use, lists the possible values of `release`, and underlines what
doesn't fit. The same [schema](https://marcllobet.github.io/semantic-git/schema.json)
can validate the file in CI.

| Key                | What it holds                                                   |
| ------------------ | --------------------------------------------------------------- |
| `types`            | The commit types you allow, each with its description and release |
| `skip`             | The bots whose commits aren't checked                           |
| `ticket.required`  | Whether every commit must name a ticket                         |

`git semantic config` shows what ends up in effect.

## `types`

The commit types you allow. **What you list is exactly what is allowed.** The key is
the type. Its value holds an optional description and an optional release:

```json
"types": {
  "feat": { "description": "Features", "release": "minor" },
  "fix": { "description": "Bug fixes", "release": "patch" },
  "feed": { "description": "Changes to the content feed" },
  "docs": "Documentation only"
}
```

A plain string is a description with no release. One type is enough, and `{}` allows
nothing.

| Key           | Values                                   | Used by                                       |
| ------------- | ---------------------------------------- | --------------------------------------------- |
| `description` | Any text                                 | `git semantic types`, `git <type> -h`, and the [section title](guide/releases.md) in changelogs |
| `release`     | `none` (default), `patch`, `minor`, `major` | [semantic-release](guide/semantic-release.md), the Action's `release` output |

Some other types teams use: `perf`, `refactor`, `test`, `chore`, `ci`, `security`,
`hotfix`, `revert`, or the [Keep a Changelog](https://keepachangelog.com/) ones
(`added`, `changed`, `deprecated`, `removed`, `fixed`).

That one list is used everywhere:

| Where                                             | What happens                                                           |
| ------------------------------------------------- | ---------------------------------------------------------------------- |
| `git semantic check`, the hook, the GitHub Action | `feed: …` passes, anything not listed is rejected.                     |
| `git semantic setup` (or `sync`)                  | You get a `git feed` command, and **only** commands for listed types.  |
| Release tools ([semantic-release](guide/semantic-release.md)…)    | Each commit counts with the release of its type, in its section.       |
| Anywhere, no setup                                | `git semantic commit feed "message"` always works.                     |

A type is **one lowercase word** (letters and digits). Release tools such as
commitlint and semantic-release parse the type that way, so `build-docs` or
`Build Docs` is ignored with a warning. For "build docs" write `build(docs): …`,
or pick a one-word type of your own.

A type can't take over a git command. Git always runs its own `merge`, `log` or
`checkout` first, so semantic-git makes no `git merge` command for a `merge` type:
it warns you, the type stays allowed, and you commit with
`git semantic commit merge`. Your own git aliases are never overwritten either.

The commands are generated into `.git/semantic-git/bin`, local to your clone and
never committed (see [how they get generated](usage.md#how-the-commands-get-generated)).
Run `git semantic setup` after changing the list. CI doesn't need the commands: the
checks read the file directly.

## `skip`

Bots write their own commit messages, so their commits aren't checked:

```json
"skip": ["dependabot", "renovate"]
```

An entry matches the start of the commit author's name (`dependabot` covers
`dependabot[bot]`), or the start of the message, for tools that commit as you. In the
GitHub Action, the pull request's author counts for its title too.

`skip` is optional: leave it out, and nobody is skipped. To skip a single pull
request, put [`[skip]` in its title](guide/ci.md#skip-one-pull-request). Merge
commits, reverts and `fixup!` / `squash!` commits made by git itself always pass, so
you don't list them.

## `ticket`

There is nothing to configure. When a branch starts with a ticket key such as
`ABC-123` (Jira and Linear style), `git <type>` copies it into the commit:
`fix(ABC-123): …`. On any other branch you get `fix: …`. Branch names are only read,
never checked.

If your team wants every commit to carry a ticket, commits without one are rejected
with:

```json
"ticket": { "required": true }
```

## Reading the file

semantic-git reads the JSON with `jq` or, without it, with `node`. One of the two is
needed. It keeps what it read in `.git/semantic-git`, so it reads the file again only
when it changes.

## The text format of earlier versions

Before 0.2, the config was a text file named `.semantic-git`:

```ini
[types]
feat      A new feature
fix       A bug fix
[skip]
dependabot
```

It still works when there's no `.semantic-git.json`. `git semantic init` converts it,
keeping the types, their descriptions, `skip` and `ticket`, and deletes it.
