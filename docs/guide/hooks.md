---
title: Husky and other hooks
---

# Husky and other hooks

Already using Husky? semantic-git doesn't replace your `commit-msg` hook. Add one
line to `.husky/commit-msg`:

```sh
git semantic check-message "$1"
```

It's the same check as the hook semantic-git installs. With lefthook, simple-git-hooks
or any other hook manager, call that same line from your `commit-msg` hook.

To let semantic-git install its own hook over yours instead:

```sh
git semantic hooks install --force
```
