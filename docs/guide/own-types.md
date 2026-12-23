---
title: Your own words
---

# Your own words

A type doesn't have to be one of the usual ones. Any word works:

```json
"types": {
  "feat": { "description": "A new feature" },
  "fix": { "description": "A bug fix" },
  "feed": { "description": "Changes to the content feed" }
}
```

```sh
git semantic setup
git feed "add rss" --dry-run
```

```text
feed: add rss
```

The description is optional, and a plain string is enough:

```json
"feed": "Changes to the content feed"
```

It shows up in `git semantic types` and in the help of the command:

```sh
git feed -h
```

```text
Creates a "feed" commit (Changes to the content feed) with a consistent message:
```

## One lowercase word

A type is one lowercase word, letters and digits, because that's what release tools
read. Your editor flags anything else, and semantic-git ignores it, with a warning:

```text
! ignoring type "Build-Docs": use one lowercase word (letters and digits)
```

For "build docs", write `build(docs): …` or choose one word, like `docs`.
