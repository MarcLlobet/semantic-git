<div align="center">

<img src="docs/public/logo.svg" alt="" width="56">

# semantic-git

**Semantic commit messages for git projects.**

`git fix` &nbsp;→&nbsp; `fix(ABC-123): handle empty cart`

[![CI](https://img.shields.io/github/actions/workflow/status/MarcLlobet/semantic-git/ci.yml?branch=main&label=CI&logo=github)](https://github.com/MarcLlobet/semantic-git/actions/workflows/ci.yml)
[![npm version](https://img.shields.io/npm/v/semantic-git?logo=npm&color=cb3837)](https://www.npmjs.com/package/semantic-git)
[![GitHub release](https://img.shields.io/github/v/release/MarcLlobet/semantic-git?logo=github&label=release)](https://github.com/MarcLlobet/semantic-git/releases)
[![package size](https://img.shields.io/npm/unpacked-size/semantic-git?label=size)](https://www.npmjs.com/package/semantic-git)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-brightgreen)](package.json)
[![npm downloads](https://img.shields.io/npm/dm/semantic-git?logo=npm&label=downloads)](https://www.npmjs.com/package/semantic-git)
[![License: MIT](https://img.shields.io/github/license/MarcLlobet/semantic-git?color=green)](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-fe5196?logo=conventionalcommits&logoColor=white)](https://www.conventionalcommits.org/)
[![bash 3.2+](https://img.shields.io/badge/bash-3.2%2B-4eaa25?logo=gnubash&logoColor=white)](https://marcllobet.github.io/semantic-git/installation/)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](CONTRIBUTING.md)

[Docs](https://marcllobet.github.io/semantic-git/) · [With your tools](docs/with-your-tools.md) · [Guide](docs/guide/first-commit.md) · [Install](docs/installation.md) · [Starter](docs/starter.md) · [Commands](docs/usage.md) · [CI](docs/guide/ci.md) · [Config](docs/configuration.md) · [Releases](https://github.com/MarcLlobet/semantic-git/releases)

<img src=".github/preview.png" alt="semantic-git preview" width="720">

</div>

## What is this?

**Already using commitlint, Husky or semantic-release? Keep them.** semantic-git
adds what they don't have: a git command for each commit type your project allows,
so the right message is the quickest one to write.

```sh
git fe⇥                           # fetch  feat  feed
git feat "add dark mode"          # feat: add dark mode
git feed "add rss"                # feed: add rss
```

The types are yours, listed in `.semantic-git.json`: there are no built-in ones, and
a type that isn't listed has no command. commitlint, semantic-release and
release-please can read that same file, so the list is written once.
**[How it fits your tools](docs/with-your-tools.md)**, or
**[see it step by step](docs/guide/first-commit.md)**.

```json
{ "types": { "feat": { "release": "minor" }, "feed": { "release": "minor" } } }
```

**Tickets are supported out of the box.** Name your branch after a ticket
(`ABC-123/fix-login-redirect`) and its key lands in the commit scope, with a
description taken from the branch name. No ticket? You still get a clean
`fix: …` message. Your tickets stay in Jira, Linear or wherever you
keep them; semantic-git only carries their keys into your commits.

| | |
| --- | --- |
| 🧩 **Your own types** | The commands come from your list, not from a fixed one: one type, ten, or words of your own. |
| 🚀 **Releases** | Each type says if it's a patch, a minor or a major. [semantic-release](docs/guide/semantic-release.md), [release-please](docs/guide/release-please.md), [commit-and-tag-version](docs/guide/commit-and-tag-version.md) and [commitlint](docs/guide/commitlint.md) read the same file, tested in CI with each of them. |
| 🎫 **Ticket support** | The key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🛡️ **Local and CI in sync** | The commit hook and the CI check read the same committed file. |
| 🪶 **Zero dependencies** | Plain bash and git, no runtime. The npm package is a few kB. |

## The same rules, locally and in CI

Your types live in one committed file. Your machine and your CI both read it, so
what passes locally passes in CI:

```mermaid
flowchart LR
  file[".semantic-git.json<br>your types, committed"]
  local["Your machine<br>git feat, git fix<br>commit-msg hook"]
  ci["CI<br>the GitHub Action"]
  main["main<br>only commits that<br>follow the list"]
  file --> local
  file --> ci
  local -- push --> ci
  ci --> main
```

- **Locally**, `git feat` and `git fix` write the message, and the commit hook
  stops any other (its own hook, or one line in Husky's).
- **In CI**, one line checks every commit of a pull request, and its title:

  ```yaml
  - uses: MarcLlobet/semantic-git@v0
  ```

Use one half or both ([why that beats either alone](docs/two-doors.md)): the commands and the hook on your machine, the check in CI.
They only share the file. See [locally, in CI, or both](docs/guide/local-or-ci.md),
and [what you can drop](docs/drop.md) (Husky for this, commitlint, a title Action)
and what you can't.

## Quick start

```sh
npm install --save-dev semantic-git    # install
npx git-semantic init                  # starter configuration: feat, fix, hook, commands

git switch -c ABC-123/fix-login-redirect
git add .
git fix                                # fix(ABC-123): fix login redirect
```

Not sure what it'll write? Add `--dry-run` and it just prints the message.

`npx git-semantic init` is the [starter configuration](docs/starter.md): it writes
`.semantic-git.json`, adds `git semantic setup` to your `prepare` script, so every
teammate and CI get the commands on `npm install`, and prepares your clone.

## Install globally

Rather have it on your machine for every repo? Install it once, then run
`git semantic init` in each repo you want to use it in:

```sh
npm install -g semantic-git
# or, no Node needed:
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

You need `git` and `bash` 3.2 or newer (the one on macOS is fine). On Windows, use
Git Bash. Pinning versions and uninstalling are in the
[installation docs](docs/installation.md).

## Choose your types

`git semantic init` writes a `.semantic-git.json` with `feat` and `fix`:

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

`types` is exactly what is allowed, and exactly which commands you get; `{}` allows
nothing. `release` is `none`, `patch`, `minor` or `major`. `skip` lists the bots
whose commits aren't checked. Thanks to the `$schema` line, your editor suggests
types and values as you type. After a change, run `git semantic setup` again (it
runs on `npm install` anyway). Details are in the
[configuration docs](docs/configuration.md).

## Learn more

- [From commit to release](docs/why.md): what every tool after your commit gets from it
- [Guide](docs/guide/first-commit.md): every feature, one page at a time
- [Installation](docs/installation.md): npm, script, clone, pinning, uninstalling
- [Commands](docs/usage.md): every command, option and example
- [Check pull requests](docs/guide/ci.md): the one-line GitHub Action
- [Configuration](docs/configuration.md): types, tickets, tools to skip
- [Troubleshooting](docs/troubleshooting.md)

## Contributing

Want to help? Awesome. Have a look at [CONTRIBUTING.md](CONTRIBUTING.md). Changes
are listed on the [releases page](https://github.com/MarcLlobet/semantic-git/releases)
and in [CHANGELOG.md](CHANGELOG.md). Every pull request that touches the docs gets
its own preview.

## License

[MIT](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE). Do what you like with it.
