---
title: Write the message from the branch
---

# Write the message from the branch

**You'll get:** commits with no typing, because the branch name is the message.

## Steps

1. On a ticket branch, leave the message out:

   ```sh
   git switch -c ABC-123/fix-login-redirect
   git fix --dry-run
   ```

## What you'll see

```text
fix(ABC-123): fix login redirect
```

The rest of the branch name becomes the message: `fix-login-redirect` reads
`fix login redirect`. Name your branches well, and most commits need no typing.

On a branch without a ticket, there's nothing to read, so you get a placeholder:

```sh
git switch main
git fix --dry-run
```

```text
fix: add fix
```

Better to write a message there.
