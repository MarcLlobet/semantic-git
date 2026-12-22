# Changelog

All notable changes are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project
adheres to [Semantic Versioning](https://semver.org/).

## Unreleased

## 0.1.0

### Added

- Installable `git-*` executables (`git feat`, `fix`, `chore`, `test`,
  `refactor`) that work without aliases or shell configuration.
- New commands: `git docs`, `style`, `perf`, `build`, `ci`.
- Options: `--dry-run`, `-h`, `--version`, `--`; any other `-` option is
  passed through to `git commit`.
- `SEMANTIC_GIT_TICKET_PATTERN` to customise ticket detection.
- Install via Homebrew, npm, or `install.sh` (with `--uninstall`).
- `git semantic`: `check` (commit ranges), `check-branch`, `check-message`,
  `hooks install|uninstall|status`, `init` and `config` to enforce the standard
  locally (commit-msg hook, `prepare` script in npm projects) and in CI.
- Custom commit types: declare `[type "<name>"]` in `.semantic-git` and the
  hook, `git semantic check` and the Action allow it; `git semantic sync`
  (or `setup`, for `prepare`) gives you a `git <name>` command, and
  `git semantic commit <name>` always works. `git semantic types` lists them
  with descriptions.
- `.semantic-git` per-repository config (`ticket.pattern`, `ticket.required`,
  `commit.type`, `branch.exempt`, `branch.pattern`).
- Composite GitHub Action (`MarcLlobet/semantic-git`) to check pull requests.
- bats unit and integration tests (the integration suite installs the packed
  npm tarball into a throwaway project), shellcheck/shfmt linting and CI.
- Documentation site (Markdown in `docs/`, Jekyll) on GitHub Pages, deployed
  with Actions for each release, plus a preview of every open pull request at
  `/PR-<number>/`.
- GitHub Action inputs `commits`, `title` and `branch`.

### Changed

- **Breaking:** the alias-based install (`git-functions.sh`,
  `git-config-aliases.ini`, sourcing from your shell rc) is removed. See the
  upgrade notes in the README.
- Options starting with `-` are no longer treated as part of the message.
- Ticket branches with no description now fall back to `add <type>`.
