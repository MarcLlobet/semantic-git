---
title: Share it with your team
---

# Share it with your team

**You'll get:** teammates with the same commands and the same hook, without doing anything.

## Steps

1. Commit two files: `.semantic-git.json` and `package.json`. The starter added this
   to your `package.json`:

   ```json
   {
     "scripts": {
       "prepare": "git semantic setup"
     }
   }
   ```

2. A teammate clones the repo and installs, as they always do:

   ```sh
   npm install
   ```

   `npm install` runs `prepare`.

## What you'll see

```text
✔ installed commit-msg hook: .git/hooks/commit-msg
+ added: git feat
+ added: git fix
```

When you change the list, your teammates get the new commands on their next
`npm install`.

## Where the commands live

`setup` writes them in `.git/semantic-git/`, inside each clone. They're never
committed, and there's nothing to add to `.gitignore`.
