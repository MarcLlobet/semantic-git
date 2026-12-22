---
title: Home
nav_order: 1
---

# semantic-git

**Semantic commit messages for git projects.**
{: .fs-6 .fw-300 }

List the commit types your project allows in `.semantic-git`. You get one git
command per type (`git feat`, `git fix`, …) that writes a
[Conventional Commits](https://www.conventionalcommits.org/) message for you, and
the same list is checked by a commit hook and in CI. Tickets are supported out of
the box: `git fix` on the branch `ABC-123/fix-login-redirect` writes
`fix(ABC-123): fix login redirect`.

Docs for release **v{{ site.version | default: "dev" }}**.
{: .text-grey-dk-000 }

[Get started](installation.md){: .btn .btn-primary .mr-2 }
[View on GitHub](https://github.com/MarcLlobet/semantic-git){: .btn }

---

## What it is

semantic-git writes semantic commit messages, and checks that your team does the
same. **Ticket support is built in:** if your branch is named after a ticket, its
key goes in the commit scope. Without a ticket you still get a clean `fix: …`
message.

It isn't an issue tracker. Your tickets stay in Jira, Linear, GitHub Issues or
wherever you keep them; semantic-git only carries their keys into your commits.

## Why

| | |
| --- | --- |
| 🚀 **Releases** | Every commit is a valid Conventional Commit, which is what tools like semantic-release, release-please and commitlint read to pick versions and write changelogs. |
| 🎫 **Ticket support** | The key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🧩 **Your own types** | The commands come from your config, not from a fixed list: list `feat`, `fix` and `chore` and you get exactly those three. |
| 🛡️ **Team alignment** | A commit hook and a CI check use the same list. Bots like dependabot can be skipped. |
| 🪶 **Zero dependencies** | Plain bash and git, no runtime. The npm package is a few kB. |

## Quick start

```sh
npm install --save-dev semantic-git
npm pkg set scripts.prepare="git semantic setup"
npm run prepare          # installs the hook, generates one git command per type

git switch -c ABC-123/fix-login-redirect
git add .
git fix                  # -> fix(ABC-123): fix login redirect
git fix "handle null"    # -> fix(ABC-123): handle null
```

The commands only exist in a repo that has been prepared, which is why `prepare`
runs it for every teammate and in CI.

Next: [Installation](installation.md), [Usage](usage.md),
[Enforce it in your team](team.md) and [Configuration](configuration.md).
