---
title: Installation
nav_order: 3
---

# Installation

You need `git` and `bash` 3.2 or newer (the one that ships with macOS is fine). On
Windows, use Git Bash, which comes with Git for Windows.

## In your project

```sh
npm install --save-dev semantic-git
npm pkg set scripts.prepare="git semantic setup"
git semantic init        # .semantic-git with feat and fix: choose your types there
npm run prepare
```

That's it. `prepare` runs after every `npm install` and `npm ci`, so your teammates
and your CI get the commit hook and the `git <type>` commands too, without doing
anything. The commands are generated in each clone, so **a repo that hasn't been
prepared has none**. See [Enforce it in your team](team.md).

## Globally (optional)

If you'd rather have it on your machine for every repo, without adding it to a
project:

```sh
npm install -g semantic-git
```

or, with no Node needed:

```sh
curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
```

Either way you get one executable, `git-semantic`. Then, **in each repo** you want
to use it in:

```sh
git semantic init        # if the repo has no .semantic-git yet
git semantic setup
```

It's per repo because the `git <type>` commands come from that repo's
`.semantic-git`, and are generated into its `.git` folder.

## More about the install script

It installs into `~/.local` (files in `~/.local/share/semantic-git`, a link in
`~/.local/bin`). If `~/.local/bin` isn't on your `PATH` yet:

```sh
export PATH="$HOME/.local/bin:$PATH"   # add this to ~/.zshrc or ~/.bashrc
```

| Setting                       | What it does                             |
| ----------------------------- | ---------------------------------------- |
| `PREFIX=/usr/local`           | install somewhere else (may need `sudo`) |
| `SEMANTIC_GIT_VERSION=v0.1.0` | pin a release instead of tracking `main` |

Pin like this: `curl -fsSL …/install.sh | SEMANTIC_GIT_VERSION=v0.1.0 bash`.
Update by running it again, and remove with `install.sh --uninstall`. You can also
clone the repo and run `./install.sh`. For npm: `npm update -g semantic-git` and
`npm uninstall -g semantic-git`.

## Did it work?

```sh
git semantic --version
git semantic types       # the types, and so the commands, this repo will get
```
