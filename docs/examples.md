---
title: Examples
nav_order: 2
---

# Examples

semantic-git has no commit types of its own. **You choose them.** Step by step:

## 1. Start with one type

Create a file named `.semantic-git` at the root of your repo, with one type:

```ini
[types]
feat
```

Then prepare the repo:

```sh
git semantic setup
```

```text
+ added: git feat
```

You now have one command, `git feat`, and nothing else:

```sh
git feat "add dark mode"
```

```text
feat: add dark mode
```

## 2. Add another type when you need it

Add `fix` to the list, and run `git semantic setup` again:

```ini
[types]
feat
fix
```

```text
+ added: git fix
```

```sh
git fix "handle empty cart"   # fix: handle empty cart
```

## 3. Use your own words

A type is any lowercase word, not only the usual ones. A description after it is
optional:

```ini
[types]
feat
fix
feed  Changes to the content feed
```

```sh
git feed "add rss"            # feed: add rss
```

## 4. Only your types pass

The list is also a rule. Messages that don't follow it are stopped:

```sh
git commit -m "fixed stuff"
```

```text
✖ Invalid commit message: "fixed stuff"
  expected: <type>(<scope>): <description>
  types:    feat fix feed
  example:  feat(ABC-123): handle empty cart
```

`docs: explain install` is stopped too, because `docs` isn't in the list. Your
teammates get the same check, and so does CI.

## 5. Look before you commit

```sh
git fix "handle empty cart" --dry-run
```

It prints the message and commits nothing.

## 6. Work on a ticket, and it's added for you

Name your branch after the ticket:

```sh
git switch -c ABC-123/fix-login-redirect
git fix "handle null"         # fix(ABC-123): handle null
```

## 7. Let the branch write the message

```sh
git fix                       # fix(ABC-123): fix login redirect
```

## 8. No types, no commits

An empty list allows nothing: no commands, and every commit is stopped.

```ini
[types]
```

```text
✖ No commit types are allowed yet: "feat: anything"
  list the ones you want in the [types] section of .semantic-git
  git semantic init writes one with feat and fix
```

---

**Next:** [install it](installation.md) in your project, see [every command](usage.md),
or [everything the file can hold](configuration.md).
