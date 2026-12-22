---
title: Home
nav_order: 1
---

# semantic-git

**Semantic commit messages for git projects.**
{: .fs-6 .fw-300 }

A few tiny git commands (`git feat`, `git fix`, …) that write
[Conventional Commits](https://www.conventionalcommits.org/) messages for you, so
every commit in your project reads the same way. Tickets are supported out of the
box: `git fix` on the branch `ABC-123/fix-login-redirect` writes
`fix(ABC-123): fix login redirect`.

Docs for release **v{{ site.version | default: "dev" }}**.
{: .text-grey-dk-000 }

[Get started](installation.md){: .btn .btn-primary .mr-2 }
[View on GitHub](https://github.com/MarcLlobet/semantic-git){: .btn }

---

## What it is

semantic-git writes semantic commit messages, and optionally checks that your
team does the same, in a commit hook and in CI. **Ticket support is built in:**
if your branch is named after a ticket, its key goes in the commit scope. Without
a ticket you still get a clean `fix: …` message.

It isn't an issue tracker. Your tickets stay in Jira, Linear, GitHub Issues or
wherever you keep them; semantic-git only carries their keys into your commits.

## Why

| | |
| --- | --- |
| 🚀 **Releases** | Every commit is a valid Conventional Commit, which is what tools like semantic-release, release-please and commitlint read to pick versions and write changelogs. |
| 🎫 **Ticket support** | The key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🛡️ **Team alignment** | A commit hook and a CI check catch the odd message out. |
| 🪶 **Zero dependencies** | Plain bash and git. No aliases, no shell config, no runtime. The npm package is a few kB. |

## Quick start

```sh
npm install -g semantic-git        # or see Installation for other ways

git switch -c ABC-123/fix-login-redirect
git add .
git fix                  # -> fix(ABC-123): fix login redirect
git fix "handle null"    # -> fix(ABC-123): handle null
```

Next: [Installation](installation.md), [Usage](usage.md) and
[Enforce it in your team](team.md).
