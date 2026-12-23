---
title: Releases in pull requests
---

# Releases in pull requests

The [GitHub Action](./ci.md) also says which release a pull request calls for. It
shows it in the summary of the run:

```text
This pull request calls for a minor release.
```

It counts the pull request's commits and its title, which a squash merge uses as the
message.

## Use it in the next steps

It's also the `release` output, so a workflow can act on it:

```yaml
steps:
  - uses: actions/checkout@v7
  - uses: MarcLlobet/semantic-git@v0
    id: semantic
  - if: steps.semantic.outputs.release == 'major'
    run: echo "This pull request breaks something: ask for a second review"
```

The output is `none`, `patch`, `minor` or `major`.

It counts each type with its `release`, the same way
[semantic-release](./semantic-release.md) does when it publishes after the merge.
