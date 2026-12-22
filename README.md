<div align="center">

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

[Docs](https://marcllobet.github.io/semantic-git/) · [Install](docs/installation.md) · [Usage](docs/usage.md) · [Team setup](docs/team.md) · [Config](docs/configuration.md) · [Releases](https://github.com/MarcLlobet/semantic-git/releases)

<img src=".github/preview.png" alt="semantic-git preview" width="720">

</div>

## What is this?

semantic-git adds a few tiny git commands (`git feat`, `git fix`, …) that write
[Conventional Commits](https://www.conventionalcommits.org/) messages for you, so
every commit in your project reads the same way. Optionally, it helps your whole
team stick to that style with a commit hook and a CI check.

**Tickets are supported out of the box.** Name your branch after a ticket
(`ABC-123/fix-login-redirect`) and its key lands in the commit scope, with a
description taken from the branch name. No ticket? You still get a clean
`fix: …` message. Your tickets stay in Jira, Linear, GitHub Issues or wherever you
keep them; semantic-git only carries their keys into your commits.

| | |
| --- | --- |
| 🚀 **Releases** | Every commit is a valid Conventional Commit, which is what tools like semantic-release, release-please and commitlint read to pick versions and write changelogs. |
| 🎫 **Ticket support** | The key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🛡️ **Team alignment** | A commit hook and a CI check catch the odd message out. |
| 🪶 **Zero dependencies** | Plain bash and git. No aliases, no shell config, no runtime. The npm package is a few kB. |

## Quick start

```sh
# 1. install it (npm shown here; there's a script and other ways too)
npm install -g semantic-git
git feat --version

# 2. work on a branch named after your ticket
git switch -c ABC-123/fix-login-redirect

# 3. stage your stuff and commit
git add .
git fix                  # -> fix(ABC-123): fix login redirect
git fix "handle null"    # -> fix(ABC-123): handle null
git fix -a "handle null" # same, but stages tracked changes first
```

Not sure what it'll write? Add `--dry-run` and it just prints the message.

Commands: `git feat`, `fix`, `chore`, `test`, `refactor`, `docs`, `style`,
`perf`, `build` and `ci`. On a branch without a ticket you get `fix: …`, so it
works everywhere.

## Install

```sh
npm install -g semantic-git
# or, no Node needed:
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

You need `git` and `bash` 3.2 or newer (the one on macOS is fine). On Windows, use
Git Bash. More ways, pinning versions and uninstalling are in the
[installation docs](docs/installation.md).

## Keep the whole team aligned

```sh
npm install --save-dev semantic-git
```

```json
{ "scripts": { "prepare": "git semantic setup" } }
```

Every `npm install` now adds a `commit-msg` hook that rejects messages that don't
follow the standard (and gives you a `git <type>` command for each custom type
you define), and CI can run the same check with the
[GitHub Action](docs/team.md#in-ci-github-actions). Rules (ticket pattern, allowed
types, branch names) live in a committed [`.semantic-git`](docs/configuration.md) file.

## Learn more

- [Installation](docs/installation.md): npm, script, clone, pinning, uninstalling
- [Usage](docs/usage.md): every command, option and example
- [Enforce it in your team](docs/team.md): hooks, `git semantic`, GitHub Action
- [Configuration](docs/configuration.md): ticket patterns, types, branch rules
- [Troubleshooting](docs/troubleshooting.md)

## Contributing

Want to help? Awesome. Have a look at [CONTRIBUTING.md](CONTRIBUTING.md). Changes
are listed on the [releases page](https://github.com/MarcLlobet/semantic-git/releases)
and in [CHANGELOG.md](CHANGELOG.md). Every pull request that touches the docs gets
its own preview.

## License

[MIT](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE). Do what you like with it.
