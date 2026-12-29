---
title: Check pull requests in CI
---

# Check pull requests in CI

**You'll get:** a check on every pull request, for its commits and its title.

The hook catches most mistakes on your machine. CI catches the rest: a teammate
without the hook, a `git commit --no-verify`, a commit made on GitHub, or a pull
request title.

## Steps

1. Add a workflow, for example `.github/workflows/semantic-git.yml`:

   ```yaml
   name: Semantic git
   on:
     pull_request:
       types: [opened, edited, synchronize, reopened]
   permissions:
     contents: read
   jobs:
     check:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v7
         - uses: MarcLlobet/semantic-git@v1
   ```

2. Commit it, and open a pull request.

## What you'll see

A check named **Semantic git / check** on the pull request. It checks every commit,
and the title, which a squash merge uses as the commit message. It reads the same
`.semantic-git.json`, so what passes on your machine passes here.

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

## Skip one pull request

Write `[skip]` anywhere in its title:

```text
[skip] Try a new release script
```

## Other CI

Install the package and run the same check:

```sh
npx git-semantic check origin/main..HEAD
```

It needs the history of the branch, so fetch it all (`git fetch --unshallow`) if
your CI clones only the last commit.
