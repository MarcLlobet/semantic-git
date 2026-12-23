---
title: Starter configuration
---

# Starter configuration

Once [installed](installation.md), one command sets up your project:

```sh
npx git-semantic init
```

```text
✔ created .semantic-git.json with feat and fix: edit "types" to choose yours
✔ added "git semantic setup" to the prepare script in package.json
✔ installed commit-msg hook: .git/hooks/commit-msg
+ added: git feat
+ added: git fix
```

It does three things:

1. **Creates `.semantic-git.json`** with two types, `feat` and `fix`. Your editor
   suggests the others teams often use as you type, or write your own.
   See [Choose your types](guide/types.md).
2. **Adds `git semantic setup` to the `prepare` script** of your `package.json`.
   `npm install` runs it, so your teammates and your CI get the same commands and
   the same hook without doing anything. A `prepare` you already had keeps its
   steps: `husky` becomes `husky && git semantic setup`.
3. **Prepares this clone:** the commit hook, and one command per type (`git feat`,
   `git fix`), plus `git semantic` itself.

Commit `.semantic-git.json` and `package.json`, and you're done.

## With the usual types

To start from the 11 types of the Angular convention, the ones commitlint's
config-conventional allows, name them:

```sh
npx git-semantic init angular
```

```text
✔ created .semantic-git.json with the 11 types of the Angular convention: edit "types" to choose yours
```

They're all written in the file, where you can change or remove any of them:

```json
"feat": { "description": "Features", "release": "minor" },
"fix": { "description": "Bug fixes", "release": "patch" },
"perf": { "description": "Performance", "release": "patch" },
"refactor": { "description": "Refactoring", "release": "none" },
"docs": { "description": "Documentation", "release": "none" },
```

…and `style`, `test`, `build`, `ci`, `chore` and `revert`, with no release.

## Run it again

It's safe: an existing `.semantic-git.json` is kept as it is, and the `prepare` script
isn't touched twice. It just prepares the clone again. A `.semantic-git` in the
[text format of earlier versions](configuration.md#the-text-format-of-earlier-versions)
is converted to JSON.

## Without npm

With a [global install](installation.md#globally-optional), run it in each repo
without `npx`:

```sh
git semantic init
```

Outside an npm project there's no `package.json` to edit: each teammate runs
`git semantic setup` once after cloning.

## Next

Make your [first commit](guide/first-commit.md). The guide then goes through
everything else, one thing per page.
