---
title: Choose your types
---

# Choose your types

**You'll get:** a `git <type>` command for each type you list.

Your types live in `.semantic-git.json`, at the root of your repo. The starter
allows two:

```json
{
  "$schema": "https://marcllobet.github.io/semantic-git/schema.json",
  "types": {
    "feat": { "description": "Features", "release": "minor" },
    "fix": { "description": "Bug fixes", "release": "patch" }
  },
  "skip": ["dependabot"]
}
```

## Steps

1. Add a line under `types`, for example `docs`:

   ```json
   "docs": { "description": "Documentation only" }
   ```

2. Run `setup`, which creates the command:

   ```sh
   git semantic setup
   ```

3. Try it:

   ```sh
   git docs explain install --dry-run
   ```

4. Commit `.semantic-git.json`, so your whole team has the same list.

To delete a type, remove its line and run `setup`: its command is gone.

## What you'll see

After `setup`:

```text
+ added: git docs
```

After the command:

```text
docs: explain install
```

And the list of your types:

```sh
git semantic types
```

```text
feat         Features
fix          Bug fixes
docs         Documentation only
```

## Your editor helps

The `$schema` line tells VS Code, JetBrains and most editors what the file can
hold. Start typing a type, and they suggest the ones teams often use (`perf`,
`refactor`, `docs`, `test`, `chore`…) with what each is for. A typo or a value that
doesn't exist is underlined before you save.
