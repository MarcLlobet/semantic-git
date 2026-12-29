---
title: Make your first commit
---

# Make your first commit

**You'll get:** a commit with the right message, written by `git feat`.

Once the [starter configuration](../starter.md) is in place:

## Steps

1. Stage a change and commit with `git feat`:

   ```sh
   git add .
   git feat add login
   ```

2. For a bug fix, use `git fix`:

   ```sh
   git fix handle empty cart   # fix: handle empty cart
   ```

## What you'll see

```text
git commit -m "feat: add login"
[main c0d089e] feat: add login
```

`git feat` wrote `feat: ` in front of your message and made the commit:

```sh
git log --oneline -1
```

```text
c0d089e feat: add login
```

You get one command per type in your `.semantic-git.json`. The starter has two, `feat`
and `fix`. You'll choose your own a few pages later.
