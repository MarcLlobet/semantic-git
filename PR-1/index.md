---
layout: default
title: "semantic-git"
---
{% raw %}
<div align="center">

# semantic-git

**Stop typing commit messages. Let your branch name do it.**

`git fix` &nbsp;→&nbsp; `fix(ABC-123): handle empty cart`

[![CI](https://img.shields.io/github/actions/workflow/status/MarcLlobet/semantic-git/ci.yml?branch=main&label=CI&logo=github)](https://github.com/MarcLlobet/semantic-git/actions/workflows/ci.yml)
[![npm version](https://img.shields.io/npm/v/semantic-git?logo=npm&color=cb3837)](https://www.npmjs.com/package/semantic-git)
[![GitHub release](https://img.shields.io/github/v/release/MarcLlobet/semantic-git?logo=github&label=release)](https://github.com/MarcLlobet/semantic-git/releases)
[![npm downloads](https://img.shields.io/npm/dm/semantic-git?logo=npm&label=downloads)](https://www.npmjs.com/package/semantic-git)
[![License: MIT](https://img.shields.io/github/license/MarcLlobet/semantic-git?color=green)](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-fe5196?logo=conventionalcommits&logoColor=white)](https://www.conventionalcommits.org/)
[![bash 3.2+](https://img.shields.io/badge/bash-3.2%2B-4eaa25?logo=gnubash&logoColor=white)](#installation)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](CONTRIBUTING.md)

[Install](#installation) · [Usage](#usage) · [Team setup](#enforce-it-in-your-team) · [Config](#configuration) · [Changelog](CHANGELOG.md)

<img src="assets/preview.png" alt="semantic-git preview" width="720">

</div>

## What is this?

You name your branches after tickets anyway (`ABC-123/fix-login-redirect`).
So why type that ticket again in every commit message?

semantic-git adds a few tiny git commands (`git feat`, `git fix`, …) that read
your branch name and write a proper [Conventional Commits](https://www.conventionalcommits.org/)
message for you. Then, if you want, it helps your whole team stick to the same
style with a hook and a CI check.

| | |
| --- | --- |
| 🔁 **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 📚 **Tidy history** | Every commit follows Conventional Commits, without anyone thinking about it. |
| 🎫 **Knows your ticket** | It picks up the ticket and a description from the branch name. |
| 🛡️ **Keeps the team honest** | A commit hook and a CI check catch the odd one out. |
| 🪶 **Nothing to configure** | Plain bash and git. No aliases, no shell config, no runtime. |

## Quick start

```sh
# 1. install it (pick any method below) and check it's there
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

## Installation

Whichever way you go, you end up with the same executables (`git-feat`,
`git-fix`, … and `git-semantic`). Git treats any `git-<name>` on your `PATH`
as a `git <name>` command, so there are no aliases to set up and we never touch
your shell config. 🙌

**You need:** `git` and `bash` 3.2 or newer (the one that ships with macOS is
fine). On Windows, use Git Bash, which comes with Git for Windows; we run the test suite there in CI.

| Method                            | Great for                     | Update                       | Uninstall                       |
| --------------------------------- | ----------------------------- | ---------------------------- | ------------------------------- |
| [npm](#npm)                       | JavaScript / Node projects    | `npm update -g semantic-git` | `npm uninstall -g semantic-git` |
| [Install script](#install-script) | Any macOS / Linux machine     | run the script again         | `install.sh --uninstall`        |
| [From a clone](#from-a-clone)     | Poking around, contributing   | `git pull && ./install.sh`   | `./install.sh --uninstall`      |

### npm

```sh
npm install -g semantic-git          # just for you
npm install --save-dev semantic-git  # for a project, so the whole team gets it
```

For a global install, make sure npm's global `bin` folder is on your `PATH`.
For a project install, jump to [Enforce it in your team](#enforce-it-in-your-team).
`npx` won't help here: it runs one command once, and you want these commands
around all the time.

### Install script

```sh
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

It installs into `~/.local` (files in `~/.local/share/semantic-git`, links in
`~/.local/bin`). If `~/.local/bin` isn't on your `PATH` yet:

```sh
export PATH="$HOME/.local/bin:$PATH"   # add this to ~/.zshrc or ~/.bashrc
```

| Setting                       | What it does                               |
| ----------------------------- | ------------------------------------------ |
| `PREFIX=/usr/local`           | install somewhere else (may need `sudo`)   |
| `SEMANTIC_GIT_VERSION=v0.1.0` | pin a release instead of tracking `main`   |

Pinning looks like this: `curl -fsSL …/install.sh | SEMANTIC_GIT_VERSION=v0.1.0 bash`.

### From a clone

```sh
git clone https://github.com/MarcLlobet/semantic-git.git
cd semantic-git
./install.sh
```

### Did it work?

```sh
command -v git-feat     # shows where it was installed
git feat --version      # semantic-git 0.1.0
git feat -h             # usage and options
```

## Usage

### Commands

| Command        | Prefix     |
| -------------- | ---------- |
| `git feat`     | `feat`     |
| `git fix`      | `fix`      |
| `git chore`    | `chore`    |
| `git test`     | `test`     |
| `git refactor` | `refactor` |
| `git docs`     | `docs`     |
| `git style`    | `style`    |
| `git perf`     | `perf`     |
| `git build`    | `build`    |
| `git ci`       | `ci`       |

```text
git <type> [--dry-run] [<git commit options>] [<message>...]
```

How the message is picked:

- Got a message? That's what gets used.
- No message, but you're on a ticket branch? The branch description is used.
- No message, no ticket? You get `add <type>`.

A few handy things:

- Anything starting with `-` goes straight to `git commit`
  (`git fix -a "message"`, `git feat --amend`).
- `--dry-run` prints the message and stops.
- `--` ends the options, so your message can start with a dash.
- `-h` shows help. Use `-h` and not `--help`: git grabs `--help` for external
  commands and goes looking for a man page.

### What's a ticket branch?

A ticket key, then `/` or `_`, then a kebab-case description:

```regexp
^[A-Z][A-Z0-9]*-[0-9]+[_/]([a-z0-9]+-?)+
```

Good: `TAG-123/a-good-example`, `XY-56789_another-good-example`.

### Examples

| Command                | Branch                | Commit message                                           |
| ---------------------- | --------------------- | -------------------------------------------------------- |
| `git feat`             | `main`                | `feat: add feat`                                         |
| `git fix any message`  | `main`                | `fix: any message`                                       |
| `git chore`            | `TAG-123/branch-desc` | `chore(TAG-123): branch desc`                            |
| `git test any message` | `TAG-123/branch-desc` | `test(TAG-123): any message`                             |
| `git fix -a`           | `TAG-123/branch-desc` | `fix(TAG-123): branch desc` (and stages tracked changes) |

## Enforce it in your team

Writing good messages is easy now. Making sure everyone does it is `git semantic`'s
job. It checks commits and branches, both on your machine and in CI.

| Command                          | What it does                                                  |
| -------------------------------- | ------------------------------------------------------------- |
| `git semantic check [<range>]`   | Checks commit subjects (default: the ones you haven't pushed). |
| `git semantic check-branch`      | Checks a branch name (default: the current one).              |
| `git semantic check-message <f>` | Checks a message file. The hook uses this.                    |
| `git semantic hooks install`     | Adds a `commit-msg` hook that rejects bad messages.           |
| `git semantic init`              | Creates a documented [`.semantic-git`](#configuration) file.  |
| `git semantic config`            | Shows what's actually in effect.                              |

### In an npm project

Add the package and let `npm install` set everyone's git up for you:

```sh
npm install --save-dev semantic-git
```

```json
{
  "scripts": {
    "prepare": "git semantic hooks install"
  }
}
```

`prepare` runs after every `npm install`, so each teammate gets the
`commit-msg` hook without lifting a finger. `git feat`, `git fix` and friends
also work inside your npm scripts. The hook finds `node_modules/.bin` on its
own, so it works from any terminal or Git GUI too.

> **Note:** already have a `commit-msg` hook (husky, for example)? `hooks install` won't
> overwrite it. Call `git semantic check-message "$1"` from your existing hook,
> or pass `--force` to replace it. And remember `git commit --no-verify`
> skips hooks, which is why CI should check as well.

### In CI (GitHub Actions)

```yaml
name: Semantic git
on: pull_request
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 0
      - uses: MarcLlobet/semantic-git@v0
        with:
          title: ${{ github.event.pull_request.title }} # squash merges use it
          branch: "true"                                # also check the branch name
```

| Input     | Default | What it does                                               |
| --------- | ------- | ---------------------------------------------------------- |
| `commits` | `true`  | Checks the commit subjects in the pull request.            |
| `title`   | empty   | Also checks this message, usually the pull request title.  |
| `branch`  | `false` | Also checks the branch name.                               |
| `range`   | auto    | Revision range to check (default: `origin/<base>..HEAD`). |

We use this action on our own pull requests, so it gets tested all the time. 🐶

Not on GitHub? Any CI works. After `npm ci`:

```sh
git semantic check origin/main..HEAD
git semantic check-branch
```

When something's off, it exits with `1` and tells you how to fix it:

```text
✖ Invalid commit message: "add thing"
  expected: <type>(<scope>): <description>
  types:    feat fix chore test refactor docs style perf build ci
  example:  fix(ABC-123): handle empty cart
```

Merge, `Revert`, `fixup!` and `squash!` commits always pass.

## Configuration

Run `git semantic init` to drop a `.semantic-git` file in your repo root, then
commit it so everyone shares the same rules. It uses regular `.gitconfig`
syntax:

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

| Key               | Default                         | What it does                                                      |
| ----------------- | ------------------------------- | ----------------------------------------------------------------- |
| `ticket.pattern`  | `^[A-Z][A-Z0-9]*-[0-9]+`        | Regex that finds the ticket at the start of the branch name.      |
| `ticket.required` | `false`                         | `git <type>` and the checks fail when there's no ticket.          |
| `commit.type`     | the ten types listed above      | Allowed commit types (repeat the key).                            |
| `branch.exempt`   | `main`, `master`, `develop`     | Branches `check-branch` always accepts (repeat the key).          |
| `branch.pattern`  | `<ticket>[_/]kebab-case`        | Replaces the default branch rule.                                 |

Two small things: backslashes in values need doubling (`\\.`), like in any git
config file, and `SEMANTIC_GIT_TICKET_PATTERN` in your environment beats
`ticket.pattern`. Not sure what's active? Run `git semantic config`.

## Troubleshooting

- **`git: 'feat' is not a git command`**: the install folder isn't on your
  `PATH`. Run `command -v git-feat` to see. For the install script add
  `~/.local/bin`; for npm add its global `bin` folder.
- **`git test` (or another command) acts weird**: a git alias with the same
  name wins over `git-*` executables. Check
  `git config --get-regexp '^alias\.'`.
- **`nothing to commit`**: these commands wrap `git commit`, so stage something
  first or pass `-a`.
- **The hook blocks a commit you know is fine**: use `git commit --no-verify`
  this once, or run `git semantic hooks uninstall`.
- **Coming from the old alias version** (`git-functions.sh` / `.gitconfig`
  aliases)? Remove the `source …/git-functions.sh` line from your shell rc and
  the `alias.feat`, `alias.fix`, … entries from your git config
  (`git config --global --remove-section alias` if those are your only
  aliases). Aliases beat `git-*` executables, so leftovers will get in the way.

## Contributing

Want to help? Awesome. Have a look at [CONTRIBUTING.md](CONTRIBUTING.md).
Changes are listed in [CHANGELOG.md](CHANGELOG.md). The docs site is rebuilt
from the tagged Markdown files on every release, and every pull request gets
its own preview at `/PR-<number>/`.

## License

[MIT](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE). Do what you like with it.

{% endraw %}
