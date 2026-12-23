---
title: Your first commit
---

# Your first commit

Once the [starter configuration](../starter.md) is in place, stage a change and
commit with `git feat`:

```sh
git add .
git feat "add login"
```

```text
git commit -m "feat: add login"
[main c0d089e] feat: add login
```

That's it. `git feat` wrote `feat: ` in front of your message and made the commit:

```sh
git log --oneline -1
```

```text
c0d089e feat: add login
```

For a bug fix, there's `git fix`:

```sh
git fix "handle empty cart"   # fix: handle empty cart
```

You get one command per type in your `.semantic-git.json`. The starter has two, `feat`
and `fix`. You'll choose your own a few pages later.
