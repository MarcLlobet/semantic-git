---
title: commitlint
---

# commitlint

[commitlint](https://commitlint.js.org/) checks commit messages, often from a Husky
hook. If your team already has it, it can check against your types instead of a list
of its own, so you can bring in semantic-git without changing what works.

## Set it up

```js
// commitlint.config.js
module.exports = require("semantic-git/commitlint");
```

It's `require`, not `extends`: commitlint adds `commitlint-config-` to names in
`extends`.

With your own rules on top:

```js
module.exports = {
  ...require("semantic-git/commitlint"),
  // your rules
};
```

## What it checks

The same as semantic-git's hook: the types in your list pass, with or without a scope
or a `!`, and anything else fails:

```sh
echo "chore: update deps" | npx commitlint
```

```text
✖   type must be one of [feat, fix, feed, docs] [type-enum]
```

The tests check that semantic-git and commitlint accept and reject the same
messages.

Next: [Releases in pull requests](./release-in-ci.md).
