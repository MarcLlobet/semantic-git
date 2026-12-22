---
title: Usage
nav_order: 3
---

# Usage

```text
git <type> [--dry-run] [<git commit options>] [<message>...]
```

## Commands

| Command        | Prefix     |
| -------------- | ---------- |
| `git feat`     | `feat`     |
| `git fix`      | `fix`      |
| `git chore`    | `chore`    |
| `git test`     | `test`     |
| `git refactor` | `refactor` |
| `git docs`     | `docs`     |
| `git style`    | `style`    |
| `git perf`     | `perf`     |
| `git build`    | `build`    |
| `git ci`       | `ci`       |

Need more tags than these ten? Define your own in
[Configuration](configuration.md#custom-types); each one gets a `git <type>`
command too.

## How the message is picked

- Got a message? That's what gets used.
- No message, but you're on a ticket branch? The branch description is used.
- No message, no ticket? You get `add <type>`.

A few handy things:

- Anything starting with `-` goes straight to `git commit`
  (`git fix -a "message"`, `git feat --amend`).
- `--dry-run` prints the message and stops.
- `--` ends the options, so your message can start with a dash.
- `-h` shows help. Use `-h` and not `--help`: git grabs `--help` for external
  commands and goes looking for a man page.

## What's a ticket branch?

A ticket key, then `/` or `_`, then a kebab-case description:

```regexp
^[A-Z][A-Z0-9]*-[0-9]+[_/]([a-z0-9]+-?)+
```

Good: `TAG-123/a-good-example`, `XY-56789_another-good-example`. The default
pattern fits Jira and Linear keys; for GitHub issue numbers or anything else,
see [Configuration](configuration.md).

## Examples

| Command                | Branch                | Commit message                                           |
| ---------------------- | --------------------- | -------------------------------------------------------- |
| `git feat`             | `main`                | `feat: add feat`                                         |
| `git fix any message`  | `main`                | `fix: any message`                                       |
| `git chore`            | `TAG-123/branch-desc` | `chore(TAG-123): branch desc`                            |
| `git test any message` | `TAG-123/branch-desc` | `test(TAG-123): any message`                             |
| `git fix -a`           | `TAG-123/branch-desc` | `fix(TAG-123): branch desc` (and stages tracked changes) |
