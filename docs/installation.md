---
title: Installation
---

# Installation

You need `git` and `bash` 3.2 or newer (the one that ships with macOS is fine). On
Windows, use Git Bash, which comes with Git for Windows.

## In your project

```sh
npm install --save-dev semantic-git
```

That's the whole install: a few kB, no dependencies. Then set your project up with
the [starter configuration](starter.md), one command.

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
git semantic init        # the starter configuration, once per repo
```

It's per repo because the `git <type>` commands come from that repo's
`.semantic-git.json`, and are generated into its `.git` folder.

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
