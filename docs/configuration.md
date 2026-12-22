---
title: Configuration
nav_order: 5
---

# Configuration

Run `git semantic init` to drop a `.semantic-git` file in your repo root, then
commit it so everyone shares the same rules. It uses regular `.gitconfig` syntax:

```ini
[ticket]
  pattern = ^[A-Z][A-Z0-9]*-[0-9]+   ; regex matched at the start of the branch name
  required = false                    ; demand a ticket in branches and commits

[commit]
  type = feat                         ; allowed types, one line each
  type = fix

[branch]
  exempt = main                       ; branches that are always fine
  pattern = ^(feature|bugfix)/[a-z0-9-]+$   ; swap the default branch rule for your own
```

| Key               | Default                     | What it does                                                 |
| ----------------- | --------------------------- | ------------------------------------------------------------ |
| `ticket.pattern`  | `^[A-Z][A-Z0-9]*-[0-9]+`    | Regex that finds the ticket at the start of the branch name. |
| `ticket.required` | `false`                     | `git <type>` and the checks fail when there's no ticket.     |
| `commit.type`     | the ten types in Usage      | Allowed commit types (repeat the key).                       |
| `branch.exempt`   | `main`, `master`, `develop` | Branches `check-branch` always accepts (repeat the key).     |
| `branch.pattern`  | `<ticket>[_/]kebab-case`    | Replaces the default branch rule.                            |

Two small things: backslashes in values need doubling (`\\.`), like in any git
config file, and `SEMANTIC_GIT_TICKET_PATTERN` in your environment beats
`ticket.pattern`. Not sure what's active? Run `git semantic config`.

## Other trackers

The default pattern fits Jira and Linear keys (`ABC-123`). For GitHub issue
numbers, branches like `42-fix-login`:

```ini
[ticket]
  pattern = ^[0-9]+
```
