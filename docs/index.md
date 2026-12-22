---
title: Home
nav_order: 1
---

# semantic-git

**Semantic commits for git, with ticket support.**
{: .fs-6 .fw-300 }

`git fix` writes `fix(ABC-123): handle empty cart` for you: the commit type, the
ticket and a description, taken from your branch name. The result is a history
that release tools can read and that traces every change back to its ticket.

Docs for release **v{{ site.version | default: "dev" }}**.
{: .text-grey-dk-000 }

[Get started](installation.md){: .btn .btn-primary .mr-2 }
[View on GitHub](https://github.com/MarcLlobet/semantic-git){: .btn }

---

## What it is, and what it isn't

semantic-git is a tiny set of git commands (`git feat`, `git fix`, …) that write
[Conventional Commits](https://www.conventionalcommits.org/) messages that carry
a ticket key. Optionally, `git semantic` checks that your team does the same, in
a commit hook and in CI.

It is **not** an issue tracker. Your tickets stay in Jira, Linear, GitHub Issues
or wherever you keep them. semantic-git just makes sure their keys end up in your
commits, consistently.

## Why

| | |
| --- | --- |
| 🚀 **Releases** | Every commit is a valid Conventional Commit, which is what tools like semantic-release, release-please and commitlint read to pick versions and write changelogs. |
| 🧵 **Tracing** | The ticket key sits in the commit scope, so `git log --grep ABC-123` finds the work, and trackers such as Jira and Linear can link commits to tickets. |
| ⚡ **Less typing** | `git fix` instead of `git commit -m "fix(ABC-123): …"`. |
| 🛡️ **Team alignment** | A commit hook and a CI check catch the odd message out. |
| 🪶 **Nothing to configure** | Plain bash and git. No aliases, no shell config, no runtime. |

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
