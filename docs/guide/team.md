---
title: Your team
---

# Your team

You commit two files: `.semantic-git.json` and `package.json`. When a teammate clones the
repo and installs:

```sh
npm install
```

```text
✔ installed commit-msg hook: .git/hooks/commit-msg
+ added: git feat
+ added: git fix
```

They have the same commands and the same hook as you, without doing anything. The
starter added this to your `package.json`, and `npm install` runs it:

```json
{
  "scripts": {
    "prepare": "git semantic setup"
  }
}
```

When you change the list, your teammates get the new commands on their next
`npm install`.

## Where the commands live

`setup` writes them in `.git/semantic-git/`, inside each clone. They're never
committed, and there's nothing to add to `.gitignore`.
