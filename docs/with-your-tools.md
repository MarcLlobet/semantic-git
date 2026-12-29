---
title: With the tools you already have
---

# With the tools you already have

If you care about commit messages, you probably have a setup for them already:
commitlint in a Husky hook, an Action that checks pull request titles,
semantic-release or release-please. **You can keep all of it.** semantic-git adds
the part they don't have, a git command for each of your types. And if some of them
only repeat your list of types, [you can drop them](drop.md).

```sh
git fe⇥
fetch  feat  feed
```

```sh
git switch -c ABC-123/fix-login-redirect
git fix                       # fix(ABC-123): fix login redirect
```

Those commands come from `.semantic-git.json`, and your other tools can read that
same file, so the list of types is written once.

## What each one does, and what semantic-git adds

| You have | It does | semantic-git adds | Together |
| --- | --- | --- | --- |
| [commitlint](guide/commitlint.md) | Rejects a wrong message after you write it | A command per type, so you write the right one in the first place | `module.exports = require("semantic-git/commitlint")`: commitlint checks the types the commands write |
| [Husky](guide/hooks.md), lefthook | Runs your hooks | Nothing to replace | Keep your hook; semantic-git doesn't install one over it |
| commitizen | Asks questions to build a message | One command, no prompt: `git fix "handle null"` | Pick one way to write commits; both write Conventional Commits |
| An Action on PR titles | Checks the title of the pull request | The same list as your machine | Keep it, or use [semantic-git's Action](guide/ci.md), which also says which release the PR calls for |
| [semantic-release](guide/semantic-release.md) | Publishes releases | Each type's release and section, from the same file | `{ "extends": "semantic-git/semantic-release" }` |
| [release-please](guide/release-please.md), [commit-and-tag-version](guide/commit-and-tag-version.md) | Release pull requests, changelogs | The sections of the changelog | One line or one command |
| An AI that writes your commits | Writes the message | Commands it can't get wrong: a type that isn't listed has no command | The agent runs `git feat "…"` like you do |

Each integration is tested in CI with the real tool, on a real repository.

## What you get from the commands

- **Your types, with tab.** `git` + <kbd>Tab</kbd> lists `feat`, `fix` and any type of
  your own next to git's commands. Nobody has to look up which types the project
  allows.
- **A type that isn't listed has no command.** commitlint stops a wrong type after
  you typed it; with semantic-git, there's nothing to type it with.
- **The ticket comes from the branch.** On `ABC-123/fix-login-redirect`, `git fix`
  writes `fix(ABC-123): fix login redirect`. [How branches are read](guide/tickets.md).
- **Preview first.** `git feat --dry-run "dark mode"` prints the message and stops.
- **Still git.** Anything that starts with `-` goes to `git commit`:
  `git fix -a "typo"`, `git feat --amend`.

## When you don't need it

- Nobody on the team commits by hand, and your messages are already right.
- You squash-merge, only the pull request title matters, and an Action checks it.
- Your types are the usual ones, and you never had to keep two lists in sync.

In those cases, what you have is enough. semantic-git is for when you want the
right message to be the fast one, with your own list of types.
