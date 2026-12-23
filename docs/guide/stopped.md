---
title: Wrong messages are stopped
---

# Wrong messages are stopped

The starter installs a commit hook. It checks every commit, including the ones you
make with plain `git commit`:

```sh
git commit -m "fixed stuff"
```

```text
✖ Invalid commit message: "fixed stuff"
  expected: <type>(<scope>): <description>
  types:    feat fix
  example:  feat(ABC-123): handle empty cart
```

The commit isn't made. A type you didn't list is stopped too:

```sh
git commit -m "chore: tidy up"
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
