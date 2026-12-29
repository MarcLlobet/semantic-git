---
title: Skip bots
---

# Skip bots

**You'll get:** bots such as Dependabot pass, though their messages aren't in your list.

Bots write their own commit messages. List them under `skip`, and their commits
aren't checked.

## Steps

1. Add the bots to `.semantic-git.json`:

   ```json
   "skip": ["dependabot", "renovate"]
   ```

   The starter already lists `dependabot`.

2. Check the commits:

   ```sh
   git semantic check
   ```

## What you'll see

```text
✔ 1 commit(s) follow the standard
```

Even with `Bump lodash from 1 to 2` among them, by `dependabot[bot]`.

An entry matches the start of the author's name, so `dependabot` covers
`dependabot[bot]`. It also matches the start of a message, for tools that commit
under your name.
