---
title: Skip bots
---

# Skip bots

Bots like Dependabot write their own commit messages, which don't follow your list.
List them under `skip`, and their commits aren't checked:

```json
"skip": ["dependabot", "renovate"]
```

The starter already lists `dependabot`.

An entry matches the start of the author's name, so `dependabot` covers
`dependabot[bot]`. It also matches the start of a message, for tools that commit
under your name:

```sh
git semantic check
```

```text
✔ 1 commit(s) follow the standard
```

Even with `Bump lodash from 1 to 2` among them, by `dependabot[bot]`.
