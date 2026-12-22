# Contributing

Thanks for helping! This is a small bash project, so setup is light.

## Setup

```sh
git clone https://github.com/MarcLlobet/semantic-git.git
cd semantic-git
npm install        # bats, TypeScript, ts-only, marked (Node 22.18+; .nvmrc says 24)
```

You also need [`shellcheck`](https://www.shellcheck.net/) and
[`shfmt`](https://github.com/mvdan/sh) for linting (`brew install shellcheck shfmt`).

## Layout

| Path                  | Purpose                                              |
| --------------------- | ---------------------------------------------------- |
| `lib/semantic-git.sh` | Commit message building, argument parsing, config.   |
| `lib/semantic-check.sh` | `git semantic`: checks, hooks, init, config.       |
| `bin/git-<type>`      | Thin wrappers that source the libraries.             |
| `action.yml`          | Composite GitHub Action that runs the checks.        |
| `site/`, `scripts/build-site.mjs` | GitHub Pages site, built from README + CHANGELOG. |
| `install.sh`          | Standalone installer / uninstaller.                  |
| `tests/unit/`         | [bats](https://github.com/bats-core/bats-core) unit tests. |
| `tests/integration/`  | Installs the packed npm tarball in a throwaway project. |
| `packaging/homebrew/` | Formula template for the Homebrew tap.               |

To add a new commit type, add `bin/git-<type>` (copy an existing wrapper), add
it to `package.json` `bin`, the README table and the loop in
`tests/semantic-git.bats`.

## Checks

```sh
npm test                  # unit + integration tests
npm run test:unit         # fast, no packaging
npm run test:integration  # npm pack, install in a temp project, real commits
npm run lint              # shellcheck + shfmt
npm run check:ts          # ts-only (no JavaScript files) + tsc --noEmit
npm run build:site        # build the docs site into _site/
scripts/check-version.sh
```

Code should work on **bash 3.2** (the macOS default): no associative arrays,
no `${var,,}`, no `mapfile`. CI only runs on Linux, so this is not verified
automatically; shellcheck catches most problems.

Repository tooling is TypeScript only (`ts-only` fails CI on `.js`/`.mjs`
files); it runs directly on Node's native type stripping. The product itself
stays plain bash with no runtime dependencies.

## Pull requests

- Use a [Conventional Commits](https://www.conventionalcommits.org/) **PR title**
  (e.g. `feat: add git docs`) and a branch named `<type>/<kebab-case>`
  (e.g. `feat/add-git-docs`). Commits, title and branch are checked by
  semantic-git itself (`.github/workflows/semantic.yml`, rules in
  `.semantic-git`). We squash-merge. Using this very tool to write your
  commits is encouraged. 🙂
- Every PR gets a docs preview at `/PR-<number>/`, linked in a comment.
  Previews are only published for branches in this repository, not forks.
- Add or update tests, and add a line under **Unreleased** in `CHANGELOG.md`.
- All checks in the `CI OK` job must pass.

## Releasing (maintainers)

1. Move the Unreleased notes in `CHANGELOG.md` under a new version heading.
2. Bump the version in `package.json`, `lib/semantic-git.sh` and the `url` in
   `packaging/homebrew/semantic-git.rb`. `scripts/check-version.sh` verifies they agree.
3. Merge, then tag and push: `git tag vX.Y.Z && git push origin vX.Y.Z`.
4. The **Release** workflow runs the full CI (lint, unit and integration tests
   on Linux and macOS, docs build), and only then continues. It creates the GitHub Release, publishes to
   npm (via trusted publishing, no token) and triggers the Homebrew tap bump
   (needs `HOMEBREW_TAP_TOKEN`; skipped when missing) and publishes the
   documentation site for that release to the `gh-pages` branch. Pushes to `main`
   do **not** change the live docs; only releases do.

### One-time setup

- Create the tap repository `MarcLlobet/homebrew-tap` with
  `Formula/semantic-git.rb` (start from `packaging/homebrew/semantic-git.rb`)
  and a `bump.yml` workflow accepting `formula`, `tag` and `sha256` inputs.
- Publish the first npm version by hand (`npm login && npm publish --access public`),
  then add a Trusted Publisher on npmjs.com: GitHub Actions, user `MarcLlobet`,
  repo `semantic-git`, workflow `release.yml`, no environment.
- Optional: add `HOMEBREW_TAP_TOKEN` as a repository secret.
- Enable branch protection on `main`: require the `CI OK` and
  `Semantic check` checks, require PRs, allow squash merging only.
- GitHub Pages is served from the `gh-pages` branch (releases publish the site
  root, pull requests publish `PR-<n>/`). Once the branch exists, set
  Settings → Pages → Source to "Deploy from a branch", `gh-pages`, `/ (root)`.
