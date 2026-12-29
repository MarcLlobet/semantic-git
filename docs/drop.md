---
title: What you can drop
---

# What you can drop

Most projects reach commit messages the same way: Husky to run a hook, commitlint
to check the message, a config package for its rules, an Action for pull request
titles, commitizen to help people write them. Each one has its own list of types,
and the lists drift apart.

semantic-git is one small package, with zero dependencies, that does the part all of
those share. Which of them can you drop? It depends on what you use them for.

## The short version

| You have | Drop it if you use it to… | Keep it if you also need… |
| --- | --- | --- |
| **Husky** | run a `commit-msg` hook that checks messages | other hooks (`pre-commit` lint, tests). Then call `git semantic check-message "$1"` from it |
| **commitlint** + a config package | check the type, the scope and the format | rules about body length, line width or letter case: semantic-git doesn't check those |
| **An Action for pull request titles** | check that the title follows Conventional Commits | nothing: [semantic-git's Action](./guide/ci.md) checks the title and the commits |
| **commitizen** | ask questions to build a message | the prompts. semantic-git is one command, no questions |
| **Separate type lists** | list the types in the commitlint config, the release rules and the changelog sections | nothing: they're [written once](./guide/releases.md) |

semantic-git does **not** replace what publishes your release.
[semantic-release](./guide/semantic-release.md), release-please and
commit-and-tag-version still publish, tag and write the changelog. What changes is
that they read your types from `.semantic-git.json` instead of a second copy.

## Why this is a better setup

**One list, written once.** With the usual stack, the allowed types live in the
commitlint config, again in the Action that checks titles, again in the release
rules, and again in the changelog sections. Add a type and you edit four places, or
miss one and a release silently skips it. Here you add it to `.semantic-git.json`
and everything reads it.

**The wrong message can't be written.** commitlint rejects a bad message after you
typed it. A type that isn't listed has no `git <type>` command, so there's nothing to
type it with, and the right message is also the quickest one to write.

**Nothing to install in CI.** The Action reads the committed file. There's no
`npm ci` of commitlint and its config just to check a title.

**Zero dependencies.** The package is plain bash and git, a few kB, with no runtime
and no transitive packages to update, audit or break. Tooling that stops a commit
shouldn't be the most fragile part of your repository.

**Hook and CI can't disagree.** Both run the same code on the same file. What passes
on your machine passes in CI.

**Tickets are part of it.** The ticket on the branch (`ABC-123/login`) ends up in
the commit scope, `feat(ABC-123): …`, and can be required. In the usual stack that's
another plugin or a hand-written regex.

## What it doesn't do

Being honest about the limits helps you decide:

- It doesn't check the body or footer of a message, line lengths or case. If you
  enforce those, keep commitlint: [it can read your types too](./guide/commitlint.md).
- It doesn't publish releases or write changelogs. It tells those tools which
  release each type calls for, and they do the rest.
- It doesn't run your other hooks. Husky or lefthook is still the right tool for
  `pre-commit`.

## How to move over

1. `npx git-semantic init`, then edit the types in `.semantic-git.json` to match
   what you allow today.
2. Replace the `commit-msg` check: remove commitlint from your hook and call
   `git semantic check-message "$1"` (or drop Husky if that was its only hook).
3. Replace the title Action with `uses: MarcLlobet/semantic-git@v0`.
4. Remove the packages you no longer use from `package.json`. If a release tool
   needs the types, [point it at the same file](./guide/releases.md).

You can do it one step at a time: each step works on its own, and
[local and CI](./guide/local-or-ci.md) don't depend on each other.
