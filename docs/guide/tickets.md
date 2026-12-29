---
title: Add the ticket from the branch
---

# Add the ticket from the branch

**You'll get:** the ticket key in the scope of every message, with nothing to type.

## Steps

1. Start the branch name with your ticket key:

   ```sh
   git switch -c ABC-123/fix-login-redirect
   ```

2. Commit with a command, here previewed:

   ```sh
   git fix handle null --dry-run
   ```

There's nothing to configure, and it works with Jira and Linear style keys
(`ABC-123`).

## What you'll see

```text
fix(ABC-123): handle null
```

The key goes in the scope, between brackets. It can be followed by `/`, `_` or `-`:

| Branch                          | `git fix handle null` writes |
| ------------------------------- | ------------------------------ |
| `ABC-123/fix-login-redirect`    | `fix(ABC-123): handle null`    |
| `XY-56789_another-good-example` | `fix(XY-56789): handle null`   |
| `main`                          | `fix: handle null`             |

On a branch without a key, you just get `fix: …`. Branch names are only read, never
checked.
