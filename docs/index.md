---
title: Home
nav_order: 1
---

# semantic-git

**Semantic commit messages for git projects.**
{: .fs-6 .fw-300 }

You write the commit types your project allows in `.semantic-git`, and each one
becomes a git command that writes a
[Conventional Commits](https://www.conventionalcommits.org/) message for you. There
are no built-in types: list only `feat`, and you get only `git feat`.

Docs for release **v{{ site.version | default: "dev" }}**.
{: .text-grey-dk-000 }

[See examples](examples.md){: .btn .btn-primary .mr-2 }
[Install](installation.md){: .btn .mr-2 }
[View on GitHub](https://github.com/MarcLlobet/semantic-git){: .btn }

---

## What it is

semantic-git writes semantic commit messages, and checks that your team does the
same. **Ticket support is built in:** if your branch is named after a ticket, its
key goes in the commit scope. Without a ticket you still get a clean `fix: …`
message.

It isn't an issue tracker. Your tickets stay in Jira, Linear or
wherever you keep them; semantic-git only carries their keys into your commits.

## Why

| | |
| --- | --- |
| 🧩 **Your own types** | The commands come from your list, not from a fixed one: one type, ten, or words of your own. |
| 🚀 **Releases** | Every commit is a valid Conventional Commit, which is what tools like semantic-release, release-please and commitlint read to pick versions and write changelogs. |
| 🎫 **Ticket support** | The key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🛡️ **Local and CI in sync** | The commit hook and the CI check read the same committed file. |
| 🪶 **Zero dependencies** | Plain bash and git, no runtime. The npm package is a few kB. |

## The same rules, locally and in CI

Your types live in one committed file. Your machine and your CI both read it, so
what passes locally passes in CI:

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

- **Locally**, `git feat` and `git fix` write the message, and the commit hook
  stops any other (its own hook, or [one line in Husky's](team.md#in-an-npm-project)).
- **In CI**, one line checks every commit of a pull request, and its title:

  ```yaml
  - uses: MarcLlobet/semantic-git@v0
  ```

## Quick start

```sh
npm install --save-dev semantic-git
npm pkg set scripts.prepare="git semantic setup"
git semantic init        # .semantic-git with feat and fix; edit it as you like
npm run prepare          # installs the hook, generates one git command per type

git switch -c ABC-123/fix-login-redirect
git add .
git fix                  # -> fix(ABC-123): fix login redirect
```

New to it? The [examples](examples.md) start from a single type.

Next: [Installation](installation.md), [Usage](usage.md),
[Enforce it in your team](team.md) and [Configuration](configuration.md).
