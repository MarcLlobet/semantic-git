---
title: Choose your types
---

# Choose your types

Your types live in `.semantic-git`, at the root of your repo. The starter allows two:

```ini
[types]
feat      A new feature
fix       A bug fix

# docs      Documentation only
# chore     Maintenance that changes neither source nor tests
```

The lines with `#` are switched off. To allow `docs`, remove its `#`:

```ini
docs      Documentation only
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

Deleting a line works the same way: run `setup` and its command is gone. To see the
types you have:

```sh
git semantic types
```

```text
feat         A new feature
fix          A bug fix
docs         Documentation only
```

Commit `.semantic-git`, so your whole team has the same list.
