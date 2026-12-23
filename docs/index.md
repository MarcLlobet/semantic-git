---
layout: home
title: semantic-git

hero:
  name: semantic-git
  text: Your commit types, as git commands.
  tagline: List the types your project allows in one file. Each one becomes a command that writes the message for you. Your machine and CI check commits against that list, and your releases come out of it.
  actions:
    - theme: brand
      text: Start the guide
      link: /guide/first-commit
    - theme: alt
      text: From commit to release
      link: /why
    - theme: alt
      text: GitHub
      link: https://github.com/MarcLlobet/semantic-git

features:
  - title: No built-in types
    details: List only feat and you get only git feat. Add fix, or a word of your own like feed, and the command follows.
    link: /guide/types
    linkText: Choose your types
  - title: Tickets come from the branch
    details: On ABC-123/fix-login-redirect, git fix writes fix(ABC-123) fix login redirect. With no ticket, a clean fix message.
    link: /guide/tickets
    linkText: How it reads branches
  - title: Same rules, locally and in CI
    details: A commit hook stops bad messages on your machine. One line in GitHub Actions checks the pull request against the same file.
    link: /guide/ci
    linkText: Check pull requests
  - title: Releases come out of it
    details: Each type says if it's a patch, a minor or a major. git semantic next gives the version, git semantic changelog the notes.
    link: /why
    linkText: From commit to release
---

<div class="badges">

[![npm version](https://img.shields.io/npm/v/semantic-git?logo=npm&color=0e7c86)](https://www.npmjs.com/package/semantic-git)
[![CI](https://img.shields.io/github/actions/workflow/status/MarcLlobet/semantic-git/ci.yml?branch=main&label=CI&logo=github)](https://github.com/MarcLlobet/semantic-git/actions/workflows/ci.yml)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-0e7c86)](https://github.com/MarcLlobet/semantic-git/blob/main/package.json)
[![package size](https://img.shields.io/npm/unpacked-size/semantic-git?label=size&color=0e7c86)](https://www.npmjs.com/package/semantic-git)
[![bash 3.2+](https://img.shields.io/badge/bash-3.2%2B-4eaa25?logo=gnubash&logoColor=white)](./installation.md)
[![License: MIT](https://img.shields.io/github/license/MarcLlobet/semantic-git?color=0e7c86)](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE)

</div>

## One file, read in two places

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

Locally, `git feat` and `git fix` write the message, and the commit hook stops any
other. In CI, one line checks every commit of a pull request, and its title:

```yaml
- uses: MarcLlobet/semantic-git@v0
```

## Quick start

```sh
npm install --save-dev semantic-git    # install
npx git-semantic init                  # starter configuration: feat, fix, hook, commands

git switch -c ABC-123/fix-login-redirect
git add .
git fix                                # fix(ABC-123): fix login redirect
```

New to it? The [guide](./guide/first-commit.md) goes one step at a time.
