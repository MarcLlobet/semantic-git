---
title: Your own words
---

# Your own words

A type doesn't have to be one of the usual ones. Any word works:

```ini
[types]
feat
fix
feed      Changes to the content feed
```

```sh
git semantic setup
git feed "add rss" --dry-run
```

```text
feed: add rss
```

The description after the word is optional. It shows up in `git semantic types` and
in the help:

```sh
git feed -h
```

```text
Creates a "feed" commit (Changes to the content feed) with a consistent message:
```

## One lowercase word

A type is one lowercase word, letters and digits, because that's what release tools
read. Anything else is ignored, with a warning:

```text
! ignoring type "Build-Docs": use one lowercase word (letters and digits)
```

For "build docs", write `build(docs): …` or choose one word, like `docs`.
