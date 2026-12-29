---
title: Locally, in CI, or both
---

# Locally, in CI, or both

**You'll get:** to know which half you need, and the steps for each.

semantic-git is two separate halves that read the same committed
`.semantic-git.json`. Use one, or both. Neither needs the other.

| | On your machine | In CI |
| --- | --- | --- |
| **What it is** | The `git <type>` commands and a `commit-msg` hook | The GitHub Action, or `git semantic check` |
| **What it does** | Writes the message for you, and rejects a wrong one when you commit | Checks every commit of a pull request, and its title |
| **What it needs** | The package installed, and `init` run (`prepare` does it for teammates) | One line in a workflow. Nothing to install in your project |
| **Can be skipped?** | Yes: `git commit --no-verify`, or a commit made on GitHub | No: it runs on the pull request |
| **Good for** | Fast feedback, and the right message being the quickest to write | The one check you can rely on |

## Only on your machine

You want the commands and the hook, and have no CI check (or a different one).

```sh
npm install --save-dev semantic-git
npx git-semantic init
```

You get `git feat`, `git fix`, and a hook that rejects messages that aren't in your
list. `init` adds `prepare` to `package.json`, so teammates get the same on
`npm install`. Nothing runs in CI.

Don't want the hook? Set `"prepare": "git semantic sync"` in `package.json` instead
of `setup`: `sync` only generates the commands.

## Only in CI

You don't want anything installed on your teammates' machines, only a gate on pull
requests.

1. Commit a `.semantic-git.json` (write it by hand, or run `npx git-semantic init`
   once and commit the file).
2. Add the Action:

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

Nobody has to install anything: the Action reads the committed file. On any other CI,
`npx git-semantic check origin/main..HEAD` does the same. See
[Check pull requests in CI](./ci.md).

## Both

Both read one file, so what passes on a machine passes in CI:

```mermaid
flowchart LR
  file[".semantic-git.json<br>your types, committed"]
  local["Local<br>git feat, git fix<br>commit-msg hook"]
  ci["CI<br>the Action"]
  file --> local
  file --> ci
```

This is what we recommend. The hook catches the mistake in a second, on the machine
where it was made. CI catches what the hook can't: a teammate who hasn't run
`npm install`, `--no-verify`, a commit made on GitHub, or a pull request title.

## The hook, next to Husky

If you already run hooks with Husky, lefthook or similar, keep them. Call
semantic-git's check from your own `commit-msg` hook instead of installing a second
one: [Check commits with Husky](./hooks.md).

Next: [What you can drop](../drop.md).
