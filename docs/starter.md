---
title: Starter configuration
---

# Starter configuration

Once [installed](installation.md), one command sets up your project:

```sh
npx git-semantic init
```

```text
✔ created .semantic-git with feat and fix: edit [types] to choose yours
✔ added "git semantic setup" to the prepare script in package.json
✔ installed commit-msg hook: .git/hooks/commit-msg
+ added: git feat
+ added: git fix
```

It does three things:

1. **Creates `.semantic-git`** with two types, `feat` and `fix`. The others teams
   often use are there as comments: remove the `#` to allow one, or write your own.
   See [Examples](examples.md).
2. **Adds `git semantic setup` to the `prepare` script** of your `package.json`.
   `npm install` runs it, so your teammates and your CI get the same commands and
   the same hook without doing anything. A `prepare` you already had keeps its
   steps: `husky` becomes `husky && git semantic setup`.
3. **Prepares this clone:** the commit hook, and one command per type (`git feat`,
   `git fix`), plus `git semantic` itself.

Commit `.semantic-git` and `package.json`, and you're done.

## Run it again

It's safe: an existing `.semantic-git` is kept as it is, and the `prepare` script
isn't touched twice. It just prepares the clone again.

## Without npm

With a [global install](installation.md#globally-optional), run it in each repo
without `npx`:

```sh
git semantic init
```

Outside an npm project there's no `package.json` to edit: each teammate runs
`git semantic setup` once after cloning.

## Next

- [Examples](examples.md): change the types, step by step
- [Local and CI in sync](team.md): the hook and the one-line GitHub Action
- [Configuration](configuration.md): everything `.semantic-git` can hold
