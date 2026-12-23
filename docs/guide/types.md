---
title: Choose your types
---

# Choose your types

Your types live in `.semantic-git.json`, at the root of your repo. The starter
allows two:

```json
{
  "$schema": "https://marcllobet.github.io/semantic-git/schema.json",
  "types": {
    "feat": { "description": "A new feature", "release": "minor" },
    "fix": { "description": "A bug fix", "release": "patch" }
  },
  "skip": ["dependabot"]
}
```

To allow `docs`, add a line under `types`:

```json
"docs": { "description": "Documentation only" }
```

Then run `setup`, which creates the command:

```sh
git semantic setup
```

```text
+ added: git docs
```

```sh
git docs "explain install" --dry-run
```

```text
docs: explain install
```

Deleting a type works the same way: run `setup` and its command is gone. To see
the types you have:

```sh
git semantic types
```

```text
feat         A new feature
fix          A bug fix
docs         Documentation only
```

## Your editor helps

The `$schema` line tells VS Code, JetBrains and most editors what the file can
hold. Start typing a type, and they suggest the ones teams often use (`perf`,
`refactor`, `docs`, `test`, `chore`…) with what each is for. A typo or a value that
doesn't exist is underlined before you save.

Commit `.semantic-git.json`, so your whole team has the same list.
