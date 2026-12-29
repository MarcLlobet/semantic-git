---
title: Use it with commitlint
---

# Use it with commitlint

**You'll get:** commitlint checking against your types, instead of a list of its own.

[commitlint](https://commitlint.js.org/) checks commit messages, often from a Husky
hook. If your team already has it, you can bring in semantic-git without changing
what works.

## Steps

1. Point its config at semantic-git:

   ```js
   // commitlint.config.js
   module.exports = require("semantic-git/commitlint");
   ```

   It's `require`, not `extends`: commitlint adds `commitlint-config-` to names in
   `extends`.

2. Or add your own rules on top:

   ```js
   module.exports = {
     ...require("semantic-git/commitlint"),
     // your rules
   };
   ```

3. Try it:

   ```sh
   echo "chore: update deps" | npx commitlint
   ```

## What you'll see

The same as semantic-git's hook: the types in your list pass, with or without a scope
or a `!`, and anything else fails:

```text
✖   type must be one of [feat, fix, feed, docs] [type-enum]
```

The tests check that semantic-git and commitlint accept and reject the same
messages.

Next: [See the release in a pull request](./release-in-ci.md).
