---
title: Installation
nav_order: 2
---

# Installation

Whichever way you install it, you get one executable, `git-semantic`. It is not the
`git feat` / `git fix` commands: those are **generated in each repo** from your
`.semantic-git`, by `git semantic setup`. Nothing is generated until you run it.

**You need:** `git` and `bash` 3.2 or newer (the one that ships with macOS is
fine). On Windows, use Git Bash, which comes with Git for Windows; the test
suite runs there in CI.

| Method                            | Great for                   | Update                       | Uninstall                       |
| --------------------------------- | --------------------------- | ---------------------------- | ------------------------------- |
| [npm](#npm)                       | JavaScript / Node projects  | `npm update -g semantic-git` | `npm uninstall -g semantic-git` |
| [Install script](#install-script) | Any macOS / Linux machine   | run the script again         | `install.sh --uninstall`        |
| [From a clone](#from-a-clone)     | Poking around, contributing | `git pull && ./install.sh`   | `./install.sh --uninstall`      |

## npm

In a project, so the whole team gets it:

```sh
npm install --save-dev semantic-git
npm pkg set scripts.prepare="git semantic setup"
npm run prepare
```

`prepare` runs after every `npm install` (and `npm ci`), so each teammate, and your
CI, get the commit hook and the `git <type>` commands. See
[Enforce it in your team](team.md).

Or globally, for yourself (then run `git semantic setup` in each repo you use it in):

```sh
npm install -g semantic-git
```

For a global install, make sure npm's global `bin` folder is on your `PATH`.
`npx` won't help here: you want these commands around all the time.

## Install script

```sh
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

It installs into `~/.local` (files in `~/.local/share/semantic-git`, a link in
`~/.local/bin`). If `~/.local/bin` isn't on your `PATH` yet:

```sh
export PATH="$HOME/.local/bin:$PATH"   # add this to ~/.zshrc or ~/.bashrc
```

| Setting                       | What it does                             |
| ----------------------------- | ---------------------------------------- |
| `PREFIX=/usr/local`           | install somewhere else (may need `sudo`) |
| `SEMANTIC_GIT_VERSION=v0.1.0` | pin a release instead of tracking `main` |

Pinning looks like this: `curl -fsSL …/install.sh | SEMANTIC_GIT_VERSION=v0.1.0 bash`.
Then run `git semantic setup` in each repo.

## From a clone

```sh
git clone https://github.com/MarcLlobet/semantic-git.git
cd semantic-git
./install.sh
```

## Did it work?

```sh
git semantic --version
cd your-repo && git semantic setup    # generates the git <type> commands
git semantic types                    # lists them
```
