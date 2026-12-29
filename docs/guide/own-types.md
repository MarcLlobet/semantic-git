---
title: Add your own types
---

# Add your own types

**You'll get:** a command named after your own word, such as `git feed`.

A type doesn't have to be one of the usual ones. Any word works.

## Steps

1. Add it to `types`:

   ```json
   "types": {
     "feat": { "description": "Features" },
     "fix": { "description": "Bug fixes" },
     "feed": { "description": "Changes to the content feed" }
   }
   ```

2. Generate the command and try it:

   ```sh
   git semantic setup
   git feed add rss --dry-run
   ```

The description is optional, and a plain string is enough:

```json
"feed": "Changes to the content feed"
```

## What you'll see

```text
feed: add rss
```

The description shows up in `git semantic types` and in the help of the command:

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
