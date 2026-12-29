---
title: Preview a message
---

# Preview a message

**You'll get:** the message a command would write, without making a commit.

## Steps

1. Add `--dry-run` to any command:

   ```sh
   git fix handle empty cart --dry-run
   ```

## What you'll see

```text
fix: handle empty cart
```

It prints the message and stops. Nothing is committed, so you can try anything.
The next pages use it in every example.
