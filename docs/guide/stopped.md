---
title: Block wrong messages
---

# Block wrong messages

**You'll get:** a commit hook that refuses any message that isn't in your list.

The starter already installs it. It checks every commit, including the ones you
make with plain `git commit`.

## Steps

1. Try a message that isn't in the list:

   ```sh
   git commit -m "fixed stuff"
   ```

2. Try a type you didn't list:

   ```sh
   git commit -m "chore: tidy up"
   ```

## What you'll see

The commit isn't made:

```text
✖ Invalid commit message: "fixed stuff"
  expected: <type>(<scope>): <description>
  types:    feat fix
  example:  feat(ABC-123): handle empty cart
```

```text
✖ Invalid commit message: "chore: tidy up"
```

Messages that follow the list pass, written by hand or by `git feat`. So do the
ones git writes itself: merges, reverts, and `fixup!` and `squash!` commits.

## An empty list

With no types, nothing passes:

```json
{ "types": {} }
```

```text
✖ No commit types are allowed yet: "feat: anything"
```
