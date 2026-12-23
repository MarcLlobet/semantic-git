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
| `bin/git-semantic`      | The one executable. `git <type>` commands are generated.  |
| `config/default.semantic-git.json` | The shipped config: what `git semantic init` copies. |
| `schema.json`           | The JSON schema of `.semantic-git.json`, also served with the docs. |
| `lib/semantic-release.sh` | The release a pull request calls for, for the Action's summary. |
| `lib/config.js`         | Reads `.semantic-git.json` in node: for the integrations and `lib/config-json.js`. |
| `lib/integrations/`     | What release tools load: semantic-release, commitlint, conventional-changelog, release-please. |
| `action.yml`            | GitHub Action that runs the checks.                       |
| `install.sh`            | Installer / uninstaller.                                  |
| `tests/unit`            | [bats](https://github.com/bats-core/bats-core) unit tests. |
| `tests/integration`     | Installs the packed npm tarball in a throwaway project.   |
| `tests/tools`           | End to end with each release tool, installed in its own folder: `scripts/install-tools.sh`, then `npm run test:tools`. |
| `docs/`                 | The docs site (VitePress). See "Docs" below.              |
| `scripts/`              | `action-check.sh` (what the Action runs), `add-previews.sh` (PR previews), `size-report.sh` (PR size comment), `build-docs.sh` (the docs site). |

There are no per-type files and no built-in types: `git semantic sync` generates the
`git <type>` commands from the `types` of the repository's `.semantic-git.json`
into `.git/semantic-git/bin`, and an empty list means none. The JSON is converted
(with jq, or `lib/config-json.js` with node) to the text format the bash code reads,
which `.semantic-git` files of earlier versions already use. `config/default.semantic-git.json`
is only the template that `git semantic init` copies; nothing else reads it. This
repository's own `.semantic-git` lists the types its commits use, and the tests use
`tests/fixture.semantic-git`.

## Checks

```sh
npm test            # unit + integration tests
npm run lint        # shellcheck + shfmt
```

Keep the code bash 3.2 friendly (the macOS default): no associative arrays,
no `${var,,}`, no `mapfile`. CI runs on Linux. The tests also run on Windows (Git Bash), by hand from
the Actions tab (`.github/workflows/windows.yml`), because there they take minutes.

## Pull requests

- Use a [Conventional Commits](https://www.conventionalcommits.org/) **PR title**
  (e.g. `feat: add git docs`). Commits and title are checked by semantic-git
  itself (`.github/workflows/semantic.yml`, with this repository's `.semantic-git`). We squash-merge, so
  the PR title is what lands on `main`.
- Add or update tests, and a line under **Unreleased** in `CHANGELOG.md`.
- The `CI OK` check must pass. A comment shows how the pull request changes the
  npm package size (it should stay tiny, with zero runtime dependencies).

## Docs

The docs are Markdown in `docs/`, built with [VitePress](https://vitepress.dev/)
and published to GitHub Pages with Actions. The site's settings and sidebar are in
`docs/.vitepress/config.mts`, its look in `docs/.vitepress/theme/`. VitePress,
Mermaid and the fonts are dev dependencies only: the npm package still has none.

```sh
npm run docs:dev     # live preview at http://localhost:5173/semantic-git/
npm run docs:build   # what CI builds (scripts/build-docs.sh)
```

**One-time setting:** in *Settings → Pages → Build and deployment*, the source has
to be **GitHub Actions**. With *Deploy from a branch*, GitHub runs its own Jekyll
build after every push to `main`, which publishes the README instead of the docs,
replaces what these workflows deployed and removes the previews.

Two workflows split the work, the same way as in
[ts-only](https://github.com/MarcLlobet/ts-only):

- `docs-preview.yml` builds the docs of a pull request that touches `docs/`,
  with a read-only token, and uploads them as an artifact.
- `pages.yml` runs from `main` (after a preview build or a release). It deploys
  the docs of the latest release plus the previews of all open pull requests at
  `/PR-<number>/` (`scripts/add-previews.sh`), and comments the link. Previews
  only exist for branches in this repository, and vanish when the PR closes.

## Releasing (maintainers)

1. Move the Unreleased notes in `CHANGELOG.md` under a new version heading and
   bump `version` in `package.json`, the only place the version lives.
2. Merge, then tag and push: `git tag vX.Y.Z && git push origin vX.Y.Z`.
3. The **Release** workflow runs CI, checks the tag matches `package.json`,
   creates the GitHub Release, moves the `v0`-style major tag and publishes to
   npm. When it finishes, **Pages** deploys the docs of that release.

### One-time setup

- Settings → Pages → Source: **GitHub Actions**.
- npm: publish the first version by hand (`npm login && npm publish --access public`),
  then add a Trusted Publisher on npmjs.com: GitHub Actions, user `MarcLlobet`,
  repo `semantic-git`, workflow `release.yml`, no environment.
- Branch protection on `main`: require `CI OK` and `Semantic check`, require
  PRs, allow squash merging only.
