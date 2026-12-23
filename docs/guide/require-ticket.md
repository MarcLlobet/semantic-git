---
title: Require a ticket
---

# Require a ticket

Does your team want every commit to name a ticket? Add this to
`.semantic-git.json`:

```json
"ticket": { "required": true }
```

Now a commit without a ticket is stopped:

```sh
git commit -m "fix: no ticket"
```

```text
✖ Missing ticket in commit message: "fix: no ticket"
  ticket.required is set: use <type>(<ticket>): <description>
  example:  fix(ABC-123): handle empty cart
```

On a [ticket branch](./tickets.md), `git fix` adds the ticket for you, so nothing
changes there:

```sh
git switch -c ABC-9/login
git fix "with ticket" --dry-run
```

```text
fix(ABC-9): with ticket
```
