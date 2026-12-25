---
layout: home
title: semantic-git

hero:
  name: semantic-git
  text: Your commit types, as git commands.
  tagline: Keep commitlint, semantic-release and your CI. semantic-git adds a git command for each of your types, so the right commit message is the quickest one to write, and your other tools read the same list.
  actions:
    - theme: brand
      text: Start the guide
      link: /guide/first-commit
    - theme: alt
      text: With your tools
      link: /with-your-tools
    - theme: alt
      text: GitHub
      link: https://github.com/MarcLlobet/semantic-git

features:
  - title: Your types, with tab
    details: git + Tab lists feat, fix and your own types next to git's commands. A type that isn't listed has no command, so there's nothing to type it with.
    link: /guide/types
    linkText: Choose your types
  - title: Tickets come from the branch
    details: On ABC-123/fix-login-redirect, git fix writes fix(ABC-123) fix login redirect. With no ticket, a clean fix message.
    link: /guide/tickets
    linkText: How it reads branches
  - title: Fits the tools you have
    details: commitlint, semantic-release and release-please read the same file. Each integration is tested in CI with the real tool.
    link: /with-your-tools
    linkText: With your tools
  - title: Same rules, locally and in CI
    details: No checks yet? A commit hook and one line in GitHub Actions check commits against the same list.
    link: /guide/ci
    linkText: Check pull requests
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
