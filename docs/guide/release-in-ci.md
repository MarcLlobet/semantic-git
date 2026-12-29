---
title: See the release in a pull request
---

# See the release in a pull request

**You'll get:** the release a pull request calls for, in its check and as a workflow output.

The [GitHub Action](./ci.md) says it for you.

## Steps

1. Open a pull request with the Action set up. Nothing else to configure.

2. To act on it in a workflow, read the `release` output:

   ```yaml
   steps:
     - uses: actions/checkout@v7
     - uses: MarcLlobet/semantic-git@v1
       id: semantic
     - if: steps.semantic.outputs.release == 'major'
       run: echo "This pull request breaks something: ask for a second review"
   ```

## What you'll see

In the summary of the run:

```text
This pull request calls for a minor release.
```

The output is `none`, `patch`, `minor` or `major`. It counts the pull request's
commits and its title, which a squash merge uses as the message, each type with its
`release`, the same way [semantic-release](./semantic-release.md) does when it
publishes after the merge.
