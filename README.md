<div align="center">

# semantic-git

**Consistent, ticket-aware commit messages from one short command.**

`git fix` &nbsp;→&nbsp; `fix(ABC-123): handle empty cart`

[![CI](https://img.shields.io/github/actions/workflow/status/MarcLlobet/semantic-git/ci.yml?branch=main&label=CI&logo=github)](https://github.com/MarcLlobet/semantic-git/actions/workflows/ci.yml)
[![npm version](https://img.shields.io/npm/v/semantic-git?logo=npm&color=cb3837)](https://www.npmjs.com/package/semantic-git)
[![GitHub release](https://img.shields.io/github/v/release/MarcLlobet/semantic-git?logo=github&label=release)](https://github.com/MarcLlobet/semantic-git/releases)
[![npm downloads](https://img.shields.io/npm/dm/semantic-git?logo=npm&label=downloads)](https://www.npmjs.com/package/semantic-git)
[![License: MIT](https://img.shields.io/github/license/MarcLlobet/semantic-git?color=green)](LICENSE)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-fe5196?logo=conventionalcommits&logoColor=white)](https://www.conventionalcommits.org/)
[![bash 3.2+](https://img.shields.io/badge/bash-3.2%2B-4eaa25?logo=gnubash&logoColor=white)](#installation)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](CONTRIBUTING.md)

[Install](#installation) · [Usage](#usage) · [Enforce it in your team](#enforce-it-in-your-team) · [Configuration](#configuration) · [Changelog](CHANGELOG.md)

<img src=".github/preview.png" alt="semantic-git preview" width="720">

</div>

## Why

| | |
| --- | --- |
| 🔁 **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 📚 **Consistent history** | Every commit follows [Conventional Commits](https://www.conventionalcommits.org/). |
| 🎫 **Ticket aware** | The ticket and description come from your branch name. |
| 🛡️ **Enforceable** | Hooks and CI checks keep the whole team aligned. |
| 🪶 **Zero dependencies** | Plain bash and git. No aliases, no shell config. |

## Quick start

```sh
# 1. install (any method below), then check it works
git feat --version

# 2. work on a branch named after your ticket
git switch -c ABC-123/fix-login-redirect

# 3. stage your changes and commit with one short command
git add .
git fix                  # -> fix(ABC-123): fix login redirect
git fix "handle null"    # -> fix(ABC-123): handle null
git fix -a "handle null" # same, staging tracked changes first
```

Not sure what the message will be? Add `--dry-run` to preview it.

## Installation

Every method installs the same executables (`git-feat`, `git-fix`, …,
`git-semantic`). Git exposes any `git-<name>` found on your `PATH` as
`git <name>`, so there are no aliases to configure and your shell config is
never touched.

**Requirements:** `git` and `bash` 3.2 or newer (the macOS default works).
Windows is supported through Git Bash on a best-effort basis.

| Method                            | Best for                      | Update                       | Uninstall                       |
| --------------------------------- | ----------------------------- | ---------------------------- | ------------------------------- |
| [npm](#npm)                       | JavaScript / Node projects    | `npm update -g semantic-git` | `npm uninstall -g semantic-git` |
| [Install script](#install-script) | Any macOS / Linux machine     | re-run the script            | `install.sh --uninstall`        |
| [From a clone](#from-a-clone)     | Trying it out, contributing   | `git pull && ./install.sh`   | `./install.sh --uninstall`      |
| [Homebrew](#homebrew)             | macOS / Linux (coming soon)   | `brew upgrade semantic-git`  | `brew uninstall semantic-git`   |

### npm

```sh
npm install -g semantic-git        # for yourself
npm install --save-dev semantic-git # for a project, so the whole team gets it
```

For a global install the npm global `bin` directory must be on your `PATH`.
For a project install see [Enforce it in your team](#enforce-it-in-your-team).
`npx` is not useful here: it runs a single command once, while this package
provides git subcommands that you want permanently available.

### Install script

```sh
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

Installs into `~/.local` (files in `~/.local/share/semantic-git`, links in
`~/.local/bin`). Make sure `~/.local/bin` is on your `PATH`:

```sh
export PATH="$HOME/.local/bin:$PATH"   # add to ~/.zshrc or ~/.bashrc
```

| Setting                       | Effect                                     |
| ----------------------------- | ------------------------------------------ |
| `PREFIX=/usr/local`           | install somewhere else (may need `sudo`)   |
| `SEMANTIC_GIT_VERSION=v0.1.0` | pin a release instead of the latest `main` |

Example: `curl -fsSL …/install.sh | SEMANTIC_GIT_VERSION=v0.1.0 bash`.

### From a clone

```sh
git clone https://github.com/MarcLlobet/semantic-git.git
cd semantic-git
./install.sh
```

### Homebrew

Coming soon:

```sh
brew install MarcLlobet/tap/semantic-git
```

### Verify the installation

```sh
command -v git-feat     # prints where the command was installed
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

- With a message, that message is used.
- Without a message on a ticket branch, the branch description is used.
- Without a message on any other branch, the message is `add <type>`.
- Any option starting with `-` is passed to `git commit`
  (`git fix -a "message"`, `git feat --amend`).
- `--dry-run` prints the message without committing.
- `--` ends options, so the message can begin with a dash.
- `-h` shows help. Use `-h`, not `--help`: git itself intercepts `--help`
  for external subcommands and looks for a man page.

### Branch pattern

A *ticket branch* starts with a ticket key, followed by `/` or `_` and a
kebab-case description:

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

`git semantic` checks that commits and branches follow the standard, locally
and in CI.

| Command                         | What it does                                                   |
| ------------------------------- | -------------------------------------------------------------- |
| `git semantic check [<range>]`  | Checks commit subjects (default: unpushed commits).            |
| `git semantic check-branch`     | Checks the branch name (default: the current branch).          |
| `git semantic check-message <f>`| Checks a message file. Used by the hook.                       |
| `git semantic hooks install`    | Installs a `commit-msg` hook that rejects bad messages.        |
| `git semantic init`             | Creates a documented [`.semantic-git`](#configuration) file.   |
| `git semantic config`           | Shows the effective configuration.                             |

### In an npm project

Add the package and let `npm install` align everyone's git:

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

`prepare` runs after every `npm install`, so each contributor gets the
`commit-msg` hook automatically, and `git feat`, `git fix`, … work from the
project's `node_modules/.bin` in npm scripts. The hook also finds
`node_modules/.bin` on its own, so it works from any terminal or Git GUI.

> [!NOTE]
> If the project already has a `commit-msg` hook (for example from husky),
> `hooks install` refuses to overwrite it. Call
> `git semantic check-message "$1"` from your existing hook instead, or pass
> `--force` to replace it. `git commit --no-verify` skips the hook, which is
> why CI should check too.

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

| Input     | Default | Meaning                                                   |
| --------- | ------- | --------------------------------------------------------- |
| `commits` | `true`  | Check the commit subjects in the pull request.            |
| `title`   | empty   | Also check this message, typically the pull request title. |
| `branch`  | `false` | Also check the branch name.                               |
| `range`   | auto    | Revision range to check (default: `origin/<base>..HEAD`). |

This repository uses the action on its own pull requests.

Or in any CI, after `npm ci`:

```sh
git semantic check origin/main..HEAD
git semantic check-branch
```

Both exit with status 1 and explain what to fix, for example:

```text
✖ Invalid commit message: "add thing"
  expected: <type>(<scope>): <description>
  types:    feat fix chore test refactor docs style perf build ci
  example:  fix(ABC-123): handle empty cart
```

Merge, `Revert`, `fixup!` and `squash!` commits are always accepted.

## Configuration

Run `git semantic init` to create a `.semantic-git` file at the repository
root and commit it, so everyone shares the same rules. It uses `.gitconfig`
syntax:

```ini
[ticket]
  pattern = ^[A-Z][A-Z0-9]*-[0-9]+   ; ERE matched at the start of the branch name
  required = false                    ; require a ticket in branches and commits

[commit]
  type = feat                         ; allowed types, one line each
  type = fix

[branch]
  exempt = main                       ; branches that are always allowed
  pattern = ^(feature|bugfix)/[a-z0-9-]+$   ; replace the default branch rule
```

| Key               | Default                         | Meaning                                                              |
| ----------------- | ------------------------------- | -------------------------------------------------------------------- |
| `ticket.pattern`  | `^[A-Z][A-Z0-9]*-[0-9]+`        | ERE that finds the ticket at the start of the branch name.           |
| `ticket.required` | `false`                         | `git <type>` and the checks fail when a ticket is missing.           |
| `commit.type`     | the ten types listed above      | Allowed commit types (repeat the key).                               |
| `branch.exempt`   | `main`, `master`, `develop`     | Branches `check-branch` always accepts (repeat the key).             |
| `branch.pattern`  | `<ticket>[_/]kebab-case`        | Replaces the default branch rule.                                    |

Backslashes in values must be doubled (`\\.`), as in any git config file.
`SEMANTIC_GIT_TICKET_PATTERN` in the environment overrides `ticket.pattern`.
Run `git semantic config` to see what is in effect.

## Troubleshooting

- **`git: 'feat' is not a git command`**: the install directory is not on your
  `PATH`. Run `command -v git-feat`. For the install script add `~/.local/bin`
  to `PATH`; for npm add its global `bin` directory.
- **`git test` (or another name) does something unexpected**: a git alias with
  the same name wins over `git-*` executables. Check
  `git config --get-regexp '^alias\.'`.
- **`nothing to commit`**: these commands wrap `git commit`, so stage first or
  pass `-a`.
- **A hook blocks a commit you know is fine**: use `git commit --no-verify`
  once, or `git semantic hooks uninstall`.
- **Upgrading from the alias version (`git-functions.sh` / `.gitconfig` aliases)**:
  remove the `source …/git-functions.sh` line from your shell rc and the
  `alias.feat`, `alias.fix`, … entries from your git config
  (`git config --global --remove-section alias` if you have no other aliases).
  Aliases take precedence over `git-*` executables.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Changes are tracked in
[CHANGELOG.md](CHANGELOG.md). The documentation site is rebuilt from the
tagged source on every release, and every pull request gets a preview at
`/PR-<number>/`.

## License

[MIT](LICENSE)
