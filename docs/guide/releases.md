---
title: Which release
---

# Which release

Each type says which release its commits call for. The starter already has two:

```json
"feat": { "description": "A new feature", "release": "minor" },
"fix": { "description": "A bug fix", "release": "patch" }
```

Ask for the next version:

```sh
git semantic next
```

```text
1.5.0
minor release, from v1.4.2:
  minor  feat       1 commit(s)
  patch  fix        1 commit(s)
  none   docs       1 commit(s)
```

It looks at the commits since your latest tag, `v1.4.2`, and takes the highest
release among them: one `feat` makes it minor.

| `release` | From 1.4.2 | For                                   |
| --------- | ---------- | ------------------------------------- |
| `none`    | no release | documentation, tests, maintenance     |
| `patch`   | 1.4.3      | bug fixes                             |
| `minor`   | 1.5.0      | new features                          |
| `major`   | 2.0.0      | changes that break what exists        |

A type without `release` calls for none.

## Breaking changes

A `!` after the type makes any commit major:

```sh
git commit -m "feat!: drop node 16"
git semantic next   # 2.0.0
```

So does a `BREAKING CHANGE:` line in the commit's body.

## In a script

The version goes to the standard output, and the reasons to the standard error. When
nothing calls for a release, the output is empty:

```sh
version="$(git semantic next)"
[ -n "$version" ] && npm version "$version"
```
