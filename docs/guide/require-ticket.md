---
title: Require a ticket
---

# Require a ticket

**You'll get:** every commit has to name a ticket, or it's stopped.

## Steps

1. Add this to `.semantic-git.json`:

   ```json
   "ticket": { "required": true }
   ```

2. Try a commit without a ticket:

   ```sh
   git commit -m "fix: no ticket"
   ```

## What you'll see

The commit is stopped:

```text
✖ Missing ticket in commit message: "fix: no ticket"
  ticket.required is set: use <type>(<ticket>): <description>
  example:  fix(ABC-123): handle empty cart
```

On a [ticket branch](./tickets.md), `git fix` adds the ticket for you, so nothing
changes there:

```sh
git switch -c ABC-9/login
git fix with ticket --dry-run
```

```text
fix(ABC-9): with ticket
```
