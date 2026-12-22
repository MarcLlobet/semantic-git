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

[Docs](https://marcllobet.github.io/semantic-git/) · [Examples](docs/examples.md) · [Install](docs/installation.md) · [Commands](docs/usage.md) · [Local and CI](docs/team.md) · [Config](docs/configuration.md) · [Releases](https://github.com/MarcLlobet/semantic-git/releases)

<img src=".github/preview.png" alt="semantic-git preview" width="720">

</div>

## What is this?

You write the commit types your project allows in a small file, `.semantic-git`.
semantic-git turns each one into a git command that writes a
[Conventional Commits](https://www.conventionalcommits.org/) message for you, and
checks every commit against the same list. There are no built-in types: list only
`feat`, and you get only `git feat`.

```ini
[types]
feat
```

```sh
git feat "add dark mode"          # feat: add dark mode
```

Add `fix`, or a word of your own like `feed`, and you get `git fix` and `git feed`.
Anything not in the list is stopped. **[See it step by step](docs/examples.md).**

**Tickets are supported out of the box.** Name your branch after a ticket
(`ABC-123/fix-login-redirect`) and its key lands in the commit scope, with a
description taken from the branch name. No ticket? You still get a clean
`fix: …` message. Your tickets stay in Jira, Linear or wherever you
keep them; semantic-git only carries their keys into your commits.

| | |
| --- | --- |
| 🧩 **Your own types** | The commands come from your list, not from a fixed one: one type, ten, or words of your own. |
| 🚀 **Releases** | Every commit is a valid Conventional Commit, which is what tools like semantic-release, release-please and commitlint read to pick versions and write changelogs. |
| 🎫 **Ticket support** | The key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🛡️ **Local and CI in sync** | The commit hook and the CI check read the same committed file. |
| 🪶 **Zero dependencies** | Plain bash and git, no runtime. The npm package is a few kB. |

## The same rules, locally and in CI

Your types live in one committed file. Your machine and your CI both read it, so
what passes locally passes in CI:

```mermaid
flowchart LR
  file[".semantic-git<br>your types, committed"]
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

## Quick start

```sh
# 1. add it to your project
npm install --save-dev semantic-git
npm pkg set scripts.prepare="git semantic setup"

# 2. choose your types
git semantic init        # writes .semantic-git with feat and fix; edit it as you like
npm run prepare          # installs the hook, generates one git command per type

# 3. commit
git switch -c ABC-123/fix-login-redirect
git add .
git fix                  # -> fix(ABC-123): fix login redirect
git fix "handle null"    # -> fix(ABC-123): handle null
```

Not sure what it'll write? Add `--dry-run` and it just prints the message.

The `git <type>` commands are **generated** by `git semantic setup`, so they only
exist in a repo that has been prepared. Putting it in the `prepare` script means
every teammate, and CI, gets them on `npm install`.

## Install globally

Rather have it on your machine for every repo? Install it once, then run
`git semantic setup` in each repo you want to use it in:

```sh
npm install -g semantic-git
# or, no Node needed:
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

You need `git` and `bash` 3.2 or newer (the one on macOS is fine). On Windows, use
Git Bash. Pinning versions and uninstalling are in the
[installation docs](docs/installation.md).

## Choose your types

`git semantic init` writes a `.semantic-git` with `feat` and `fix`, and the types
teams often use as comments, ready to switch on:

```ini
[types]
feat      A new feature
fix       A bug fix
# docs      Documentation only
# chore     Maintenance that changes neither source nor tests

[skip]
dependabot
```

`[types]` is exactly what is allowed, and exactly which commands you get. An empty
list allows nothing. `[skip]` lists the bots whose commits aren't checked. That's
the whole file, with no patterns to define. After a change, run
`git semantic setup` again (it runs on `npm install` anyway). Details are in the
[configuration docs](docs/configuration.md); for the hook and the GitHub Action,
see [Local and CI in sync](docs/team.md).

## Learn more

- [Examples](docs/examples.md): from one type to your own, step by step
- [Installation](docs/installation.md): npm, script, clone, pinning, uninstalling
- [Commands](docs/usage.md): every command, option and example
- [Local and CI in sync](docs/team.md): the hook, `git semantic`, GitHub Action
- [Configuration](docs/configuration.md): types, tickets, tools to skip
- [Troubleshooting](docs/troubleshooting.md)

## Contributing

Want to help? Awesome. Have a look at [CONTRIBUTING.md](CONTRIBUTING.md). Changes
are listed on the [releases page](https://github.com/MarcLlobet/semantic-git/releases)
and in [CHANGELOG.md](CHANGELOG.md). Every pull request that touches the docs gets
its own preview.

## License

[MIT](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE). Do what you like with it.
