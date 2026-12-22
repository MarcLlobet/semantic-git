---
title: Enforce it in your team
nav_order: 4
---

{% raw %}

# Enforce it in your team

Writing good messages is easy now. Making sure everyone does it is
`git semantic`'s job. It checks commit messages, both on your machine and
in CI.

| Command                          | What it does                                                   |
| -------------------------------- | -------------------------------------------------------------- |
| `git semantic setup`             | Installs the hook and generates the `git <type>` commands. Meant for `prepare`. |
| `git semantic sync`              | Only generates the `git <type>` commands.                      |
| `git semantic check [<range>]`   | Checks commit subjects (default: the ones you haven't pushed). |
| `git semantic check-message <f>` | Checks a message file. The hook uses this.                     |
| `git semantic hooks install`     | Installs only the `commit-msg` hook.                           |
| `git semantic types`             | Lists the allowed types and their descriptions.                |
| `git semantic init`              | Creates a documented [`.semantic-git`](configuration.md) file. |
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

Add the package and let `npm install` set everyone's git up for you:

```sh
npm install --save-dev semantic-git
```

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

**Note:** already have a `commit-msg` hook (husky, for example)? `hooks install`
won't overwrite it. Call `git semantic check-message "$1"` from your existing
hook, or pass `--force` to replace it. And remember `git commit --no-verify`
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
      - uses: actions/checkout@v6
        with:
          fetch-depth: 0
      - uses: MarcLlobet/semantic-git@v0
        with:
          title: ${{ github.event.pull_request.title }} # squash merges use it
```

| Input     | Default | What it does                                               |
| --------- | ------- | ---------------------------------------------------------- |
| `commits` | `true`  | Checks the commit subjects in the pull request.            |
| `title`   | empty   | Also checks this message, usually the pull request title.  |
| `range`   | auto    | Revision range to check (default: `origin/<base>..HEAD`). |

We use this action on our own pull requests, so it gets tested all the time. 🐶

The Action only needs the committed `.semantic-git` file: the checks read the
allowed types from it, so there is nothing to generate for it.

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
  types:    feat fix chore test refactor docs style perf build ci
  example:  fix(ABC-123): handle empty cart
```

Merge, `Revert`, `fixup!` and `squash!` commits always pass.

{% endraw %}
