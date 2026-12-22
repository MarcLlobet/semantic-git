---
title: Local and CI in sync
---

# Local and CI in sync

The same `.semantic-git` decides on your machine and in CI. You commit with the
types it lists, the commit hook stops the rest before they leave your machine, and
CI checks the pull request against that same file. There is no second list to keep
in sync.

```mermaid
flowchart LR
  file[".semantic-git<br>your types, committed"]
  local["Your machine<br>git feat, git fix<br>commit-msg hook"]
  ci["CI<br>the GitHub Action"]
  main["main<br>only commits that<br>follow the list"]
  file --> local
  file --> ci
  local -- push --> ci
  ci --> main
```

Most problems are caught locally, where they are cheap to fix. CI is there for what
gets past: a teammate without the hook, a `git commit --no-verify`, a commit made in
the browser or a pull request title.

| Command                          | What it does                                                   |
| -------------------------------- | -------------------------------------------------------------- |
| `git semantic setup`             | Installs the hook and generates the `git <type>` commands. Meant for `prepare`. |
| `git semantic sync`              | Only generates the `git <type>` commands.                      |
| `git semantic check [<range>]`   | Checks commit subjects (default: the ones you haven't pushed). |
| `git semantic check-message <f>` | Checks a message file. The hook uses this.                     |
| `git semantic hooks install`     | Installs only the `commit-msg` hook.                           |
| `git semantic types`             | Lists the allowed types and their descriptions.                |
| `git semantic init`              | The [starter configuration](starter.md): `.semantic-git`, the `prepare` script and setup. |
| `git semantic config`            | Shows what's actually in effect.                               |

## How the commands get generated

Nothing ships a `git feat` or `git fix`. `git semantic setup` reads the
[`[types]`](configuration.md#types) list and writes one tiny executable per type
into `.git/semantic-git/bin`. Because that folder is inside `.git`, it is local to
your clone and can never be committed. Git only finds commands on `PATH`, and that
folder isn't on it, so each one also gets a git alias pointing at it (stored in
`.git/config`, also local).

- List `feat`, `fix` and `chore`, and you get exactly those three commands.
- Remove one from the list and run `setup` again: its command is removed.
- **No `prepare`, no commands.** A fresh clone has none until `setup` has run,
  which is why it belongs in your `prepare` script.
- The hook and the commands call the exact `git-semantic` that generated them, so
  they don't depend on your `PATH`.

## In an npm project

The [starter configuration](starter.md) adds `git semantic setup` to the `prepare`
script, so `npm install` sets everyone's git up:

```json
{
  "scripts": {
    "prepare": "git semantic setup"
  }
}
```

`prepare` runs after every `npm install` (and `npm ci`), so each teammate gets the
`commit-msg` hook and the `git <type>` commands without lifting a finger. The
generated pieces live only in that clone's `.git` folder: nothing to commit or
gitignore. In CI, `npm ci` runs `prepare` too, so the same commands exist there. `git feat`, `git fix` and friends also work inside
your npm scripts. The hook finds `node_modules/.bin` on its own, so it works from
any terminal or Git GUI too.

**Already using Husky?** `hooks install` won't overwrite your `commit-msg` hook.
Add one line to `.husky/commit-msg` instead:

```sh
git semantic check-message "$1"
```

Any other hook manager works the same way, or pass `--force` to let semantic-git
replace the hook. And remember `git commit --no-verify`
skips hooks, which is why CI should check as well.

## In CI (GitHub Actions)

```yaml
name: Semantic git
on:
  pull_request:
    types: [opened, edited, synchronize, reopened] # "edited": the title changed
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: MarcLlobet/semantic-git@v0
```

That's all: the Action has no settings. On a pull request it checks its commits and
its title, which a squash merge uses as the commit message, against the committed
`.semantic-git`. It fetches the commits it needs itself, so `actions/checkout` needs
no `fetch-depth`. Anywhere else, it checks the commits you haven't pushed, or the
last one.

We use this action on our own pull requests, so it gets tested all the time.

### Skip one pull request

Put `[skip]` anywhere in the pull request title, for example `[skip] Try something`,
and the Action checks nothing: neither the commits nor the title. It passes.

### Other CI

Not on GitHub? Any CI works. After installing:

```sh
git semantic check origin/main..HEAD
```

When something's off, it exits with `1` and tells you how to fix it:

```text
✖ Invalid commit message: "add thing"
  expected: <type>(<scope>): <description>
  types:    feat fix
  example:  feat(ABC-123): handle empty cart
```

Merge, `Revert`, `fixup!` and `squash!` commits always pass.

