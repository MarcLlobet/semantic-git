---
title: Preview a message
---

# Preview a message

Not sure what a command will write? Add `--dry-run`:

```sh
git fix "handle empty cart" --dry-run
```

```text
fix: handle empty cart
```

It prints the message and stops. Nothing is committed, so you can try anything.
The next pages use it in every example.
