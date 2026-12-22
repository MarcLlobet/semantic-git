---
title: Enforce it in your team
nav_order: 4
---

{% raw %}

# Enforce it in your team

Writing good messages is easy now. Making sure everyone does it is
`git semantic`'s job. It checks commits and branches, both on your machine and
in CI.

| Command                          | What it does                                                   |
| -------------------------------- | -------------------------------------------------------------- |
| `git semantic check [<range>]`   | Checks commit subjects (default: the ones you haven't pushed). |
| `git semantic check-branch`      | Checks a branch name (default: the current one).               |
| `git semantic check-message <f>` | Checks a message file. The hook uses this.                     |
| `git semantic setup`             | Installs the hook and the commands for your custom types. Meant for `prepare`. |
| `git semantic hooks install`     | Adds a `commit-msg` hook that rejects bad messages.            |
| `git semantic sync`              | Creates a `git <type>` command for each custom type.           |
| `git semantic types`             | Lists the allowed types and their descriptions.                |
| `git semantic init`              | Creates a documented [`.semantic-git`](configuration.md) file. |
| `git semantic config`            | Shows what's actually in effect.                               |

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
`commit-msg` hook, and a `git <type>` command for every [custom type](configuration.md#custom-types),
without lifting a finger. The generated pieces live only in that clone's
`.git` folder: nothing to commit or gitignore. `git feat`, `git fix` and friends also work inside
your npm scripts. The hook finds `node_modules/.bin` on its own, so it works from
any terminal or Git GUI too.

**Note:** already have a `commit-msg` hook (husky, for example)? `hooks install`
won't overwrite it. Call `git semantic check-message "$1"` from your existing
hook, or pass `--force` to replace it. And remember `git commit --no-verify`
skips hooks, which is why CI should check as well.

## In CI (GitHub Actions)

```yaml
name: Semantic git
on: pull_request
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
          branch: "true"                                # also check the branch name
```

| Input     | Default | What it does                                               |
| --------- | ------- | ---------------------------------------------------------- |
| `commits` | `true`  | Checks the commit subjects in the pull request.            |
| `title`   | empty   | Also checks this message, usually the pull request title.  |
| `branch`  | `false` | Also checks the branch name.                               |
| `range`   | auto    | Revision range to check (default: `origin/<base>..HEAD`). |

We use this action on our own pull requests, so it gets tested all the time. 🐶

CI only needs the committed `.semantic-git` file: the checks read the allowed
types from it, so there is nothing to generate there.

Not on GitHub? Any CI works. After installing:

```sh
git semantic check origin/main..HEAD
git semantic check-branch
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
