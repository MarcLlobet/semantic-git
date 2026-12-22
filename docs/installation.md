---
title: Installation
nav_order: 2
---

# Installation

Whichever way you go, you end up with the same executables (`git-feat`,
`git-fix`, … and `git-semantic`). Git treats any `git-<name>` on your `PATH` as
a `git <name>` command, so there are no aliases to set up and your shell config
is never touched.

**You need:** `git` and `bash` 3.2 or newer (the one that ships with macOS is
fine). On Windows, use Git Bash, which comes with Git for Windows; the test
suite runs there in CI.

| Method                         | Great for                   | Update                       | Uninstall                       |
| ------------------------------ | --------------------------- | ---------------------------- | ------------------------------- |
| [npm](#npm)                    | JavaScript / Node projects  | `npm update -g semantic-git` | `npm uninstall -g semantic-git` |
| [Install script](#install-script) | Any macOS / Linux machine | run the script again         | `install.sh --uninstall`        |
| [From a clone](#from-a-clone)  | Poking around, contributing | `git pull && ./install.sh`   | `./install.sh --uninstall`      |

## npm

```sh
npm install -g semantic-git          # just for you
npm install --save-dev semantic-git  # for a project, so the whole team gets it
```

For a global install, make sure npm's global `bin` folder is on your `PATH`. For
a project install, see [Enforce it in your team](team.md#in-an-npm-project).
`npx` won't help here: it runs one command once, and you want these commands
around all the time.

## Install script

```sh
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

It installs into `~/.local` (files in `~/.local/share/semantic-git`, links in
`~/.local/bin`). If `~/.local/bin` isn't on your `PATH` yet:

```sh
export PATH="$HOME/.local/bin:$PATH"   # add this to ~/.zshrc or ~/.bashrc
```

| Setting                       | What it does                             |
| ----------------------------- | ---------------------------------------- |
| `PREFIX=/usr/local`           | install somewhere else (may need `sudo`) |
| `SEMANTIC_GIT_VERSION=v0.1.0` | pin a release instead of tracking `main` |

Pinning looks like this: `curl -fsSL …/install.sh | SEMANTIC_GIT_VERSION=v0.1.0 bash`.

## From a clone

```sh
git clone https://github.com/MarcLlobet/semantic-git.git
cd semantic-git
./install.sh
```

## Did it work?

```sh
command -v git-feat     # shows where it was installed
git feat --version
git feat -h             # usage and options
```
