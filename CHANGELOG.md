# Changelog

All notable changes are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project
adheres to [Semantic Versioning](https://semver.org/).

## Unreleased

## 0.1.0

### Added

- `git semantic setup` (for your `prepare` script) installs the commit-msg hook
  and generates one `git <type>` command for every type in `.semantic-git`, and
  only those. They are written to `.git/semantic-git/bin` (local, never
  committed) and reached through git aliases; nothing is shipped per type, so
  `feat`, `fix` and `chore` give you exactly `git feat`, `git fix` and `git chore`.
  `git semantic sync` generates only the commands.
- `git semantic commit <type>` commits with any allowed type, no setup needed.
- `git semantic check`, `check-message`, `types`, `init` and `config`, to enforce
  the standard locally (commit-msg hook) and in CI.
- `.semantic-git` per-repository config: `[types]` (a name and a description per
  line; what you list is what is allowed) and `[skip]` (bots whose commits are not
  checked, dependabot by default). `git semantic init` copies the shipped
  `config/default.semantic-git`, which is also read when a repo has no
  `.semantic-git`.
- Tickets such as `ABC-123` are found in the branch name with nothing to configure.
  `[ticket] required = true` rejects commits without one.
- Options `--dry-run`, `-h`, `--version` and `--`; any other `-` option is passed
  through to `git commit`.
- Install via npm or `install.sh` (with `--uninstall`).
- GitHub Action (`MarcLlobet/semantic-git`) with inputs `commits`, `title`, `range`.
  `[skip]` in the pull request title turns the check off.
- bats unit and integration tests (the integration suite installs the packed
  npm tarball into a throwaway project), shellcheck/shfmt linting and CI.
- Documentation site (Markdown in `docs/`, Jekyll) on GitHub Pages, deployed
  with Actions for each release, plus a preview of every open pull request at
  `/PR-<number>/`.

### Changed

- **Breaking:** the alias-based install (`git-functions.sh`,
  `git-config-aliases.ini`, sourcing from your shell rc) is removed. See the
  upgrade notes in the Troubleshooting docs.
- Options starting with `-` are no longer treated as part of the message.
- Ticket branches with no description now fall back to `add <type>`.
- **Breaking, vs. earlier drafts:** `git feat`, `git fix`, … are no longer shipped
  as files. Run `git semantic setup` (ideally from `prepare`) to get the commands.
- Branch names are no longer checked (`check-branch` and the Action's `branch`
  input are gone); the branch is only read to find the ticket.
