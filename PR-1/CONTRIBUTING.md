---
layout: default
title: "Contributing"
---
{% raw %}
# Contributing

Thanks for helping! This is a small bash project, so setup is light.

## Setup

```sh
git clone https://github.com/MarcLlobet/semantic-git.git
cd semantic-git
npm install        # installs bats, the test runner
```

For linting, install [`shellcheck`](https://www.shellcheck.net/) and
[`shfmt`](https://github.com/mvdan/sh) (`brew install shellcheck shfmt`).

## Layout

| Path                    | Purpose                                                   |
| ----------------------- | --------------------------------------------------------- |
| `lib/semantic-git.sh`   | Commit messages, argument parsing, config.                |
| `lib/semantic-check.sh` | `git semantic`: checks, hooks, init, config.              |
| `bin/git-<type>`        | Thin wrappers that source the libraries.                  |
| `action.yml`            | GitHub Action that runs the checks.                       |
| `install.sh`            | Installer / uninstaller.                                  |
| `tests/unit`            | [bats](https://github.com/bats-core/bats-core) unit tests. |
| `tests/integration`     | Installs the packed npm tarball in a throwaway project.   |
| `scripts/`, `site/`     | Docs site assembly and publishing (see below).            |

To add a commit type: copy a `bin/git-<type>` wrapper, add it to `package.json`
`bin`, the README table and the loop in `tests/unit/semantic-git.bats`.

## Checks

```sh
npm test            # unit + integration tests
npm run lint        # shellcheck + shfmt
```

Keep the code bash 3.2 friendly (the macOS default): no associative arrays,
no `${var,,}`, no `mapfile`. CI runs on Linux, plus an informational Windows
(Git Bash) job.

## Pull requests

- Use a [Conventional Commits](https://www.conventionalcommits.org/) **PR title**
  (e.g. `feat: add git docs`) and a branch named `<type>/<kebab-case>`
  (e.g. `feat/add-git-docs`). Commits, title and branch are checked by
  semantic-git itself (`.github/workflows/semantic.yml`, rules in
  `.semantic-git`). We squash-merge, so the PR title is what lands on `main`.
- Add or update tests, and a line under **Unreleased** in `CHANGELOG.md`.
- The `CI OK` check must pass.

## Docs

The docs site is plain Markdown (`README.md`, `CHANGELOG.md`,
`CONTRIBUTING.md`) rendered by GitHub Pages with Jekyll; there is nothing to
install. `scripts/build-site.sh` assembles the source, and every pull request
gets a preview at `/PR-<number>/` (only for branches in this repository).
Releases publish the site root. Both go to the `gh-pages` branch.

## Releasing (maintainers)

1. Move the Unreleased notes in `CHANGELOG.md` under a new version heading and
   bump `version` in `package.json`, the only place the version lives.
2. Merge, then tag and push: `git tag vX.Y.Z && git push origin vX.Y.Z`.
3. The **Release** workflow runs CI, checks the tag matches `package.json`,
   creates the GitHub Release, moves the `v0`-style major tag, publishes to npm
   and publishes the docs.

### One-time setup

- Settings → Pages → Source: "Deploy from a branch", `gh-pages`, `/ (root)`.
- npm: publish the first version by hand (`npm login && npm publish --access public`),
  then add a Trusted Publisher on npmjs.com: GitHub Actions, user `MarcLlobet`,
  repo `semantic-git`, workflow `release.yml`, no environment.
- Branch protection on `main`: require `CI OK` and `Semantic check`, require
  PRs, allow squash merging only.

{% endraw %}
