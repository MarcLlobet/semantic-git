---
title: Two halves, one file
---

# The commit message has two doors. Guard both.

A wrong message can get in through two doors:

- **Your machine**, when someone types `git commit`.
- **Your pull request**, when it's opened, edited or merged.

Most tools guard one door. A hook (Husky and commitlint) protects the first, but a
teammate can skip it with `--no-verify`, or edit a commit on GitHub. A pull request
Action protects the second, but tells you the problem after you wrote the message
and pushed.

**semantic-git guards both, from the same file.** It isn't one or the other: use the
hook, the Action, or both.

```mermaid
flowchart LR
  file[".semantic-git.json<br>one list of types"]
  subgraph machine["Door 1: your machine"]
    cmd["git feat, git fix<br>write the right message"]
    hook["commit-msg hook<br>rejects the wrong one"]
  end
  subgraph pr["Door 2: your pull request"]
    act["The Action<br>checks commits and title"]
  end
  file --> cmd
  file --> hook
  file --> act
```

## Watch it work

One file, committed:

```json
{
  "types": {
    "feat": { "description": "Features", "release": "minor" },
    "fix": { "description": "Bug fixes", "release": "patch" }
  }
}
```

### Door 1: your machine

```sh
git switch -c ABC-123/login
git feat add login
```

```text
feat(ABC-123): add login
```

A message you write by hand is checked by the hook:

```sh
git commit -m "added login"
```

```text
✖ Invalid commit message: "added login"
  expected: <type>(<scope>): <description>
  types:    feat fix
  example:  feat(ABC-123): handle empty cart
```

### Door 2: your pull request

One line in your workflow:

```yaml
- uses: MarcLlobet/semantic-git@v0
```

It checks every commit of the pull request, and its title. A commit that got past
the hook fails here, with the same message:

```text
✖ Invalid commit message: "chore: update deps"
  expected: <type>(<scope>): <description>
  types:    feat fix
  example:  feat(ABC-123): handle empty cart
```

`chore` isn't in the file, so it fails in both places. Add it once, and both accept
it.

## What you stop needing

|                                         | Husky and commitlint | An Action for titles | **semantic-git**        |
| --------------------------------------- | :------------------: | :------------------: | :---------------------: |
| Rejects a wrong message on your machine |          ✅          |          ❌          |           ✅            |
| Checks the pull request, and its title  |          ❌          |          ✅          |           ✅            |
| Still works after `git commit --no-verify` |       ❌          |          ✅          |   ✅ (in CI)            |
| Writes the right message for you        |          ❌          |          ❌          |           ✅            |
| One list of types for everything        |          ❌          |          ❌          |           ✅            |
| Packages to install                     |          72          |         none         |    **0** dependencies   |
| Size on disk                            |        28 MB         |           –          |     **18 kB** packed    |

The 72 packages and 28 MB are what `npm install --save-dev husky @commitlint/cli
@commitlint/config-conventional` adds to a new project (measured with npm 11).
semantic-git has no dependencies: it's plain bash and git.

You don't have to choose, and you don't have to stack three tools whose lists drift
apart.

## What it won't do

- It doesn't check the body of a message, line lengths or letter case. If you enforce
  those, keep commitlint: [it can read the same file](./guide/commitlint.md).
- It doesn't publish releases or write changelogs.
  [semantic-release](./guide/semantic-release.md) and the like do, and they read the
  same file too.
- It doesn't run your other hooks. Keep Husky for `pre-commit`.

Pick your path: [locally, in CI, or both](./guide/local-or-ci.md), or see
[what you can drop](./drop.md).
