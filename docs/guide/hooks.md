---
title: Check commits with Husky
---

# Check commits with Husky

**You'll get:** the same check as semantic-git's hook, run by the hook manager you already use.

Already using Husky? semantic-git doesn't replace your `commit-msg` hook.

## Steps

1. Add one line to `.husky/commit-msg`:

   ```sh
   git semantic check-message "$1"
   ```

2. Commit with a message that isn't in your list, to see it work:

   ```sh
   git commit -m "Add new stuff"
   ```

## What you'll see

```text
✖ Invalid commit message: "Add new stuff"
  expected: <type>(<scope>): <description>
  types:    feat fix
```

With lefthook, simple-git-hooks or any other hook manager, call that same line from
your `commit-msg` hook.

To let semantic-git install its own hook over yours instead:

```sh
git semantic hooks install --force
```
