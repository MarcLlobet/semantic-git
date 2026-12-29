---
title: Pass options to git commit
---

# Pass options to git commit

**You'll get:** every `git commit` option, on your `git <type>` commands.

Anything that starts with `-` goes to `git commit`.

## Steps

1. To stage your changes and commit in one go, use `-a`, as with `git commit -a`:

   ```sh
   git fix -a "handle null"
   ```

2. Others work the same way:

   ```sh
   git feat --amend                 # change the last commit
   git fix --no-verify "wip"        # skip the commit hook, this once
   git feat -S "add login"          # sign the commit
   ```

## A message that starts with a dash

`--` ends the options. Everything after it is the message:

```sh
git fix --dry-run -- "-1 is a valid id"
```

```text
fix: -1 is a valid id
```

## Help

`-h` shows a command's help. Use `-h` and not `--help`: git takes `--help` for
itself and looks for a manual page.

## When `git <type>` can't exist

Git always runs its own commands first, so a type called `merge` gets no `git merge`.
`git semantic` works for every type:

```sh
git semantic merge "join the two configs"
```

It also works in a clone where `setup` hasn't run yet.
