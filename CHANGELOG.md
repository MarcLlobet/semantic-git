# Changelog

**From the release after 0.1.0, the notes are in
[GitHub Releases](https://github.com/MarcLlobet/semantic-git/releases)**: semantic-release
writes them from the pull request titles, with this repository's own types. This file
keeps what came before.

## Since 0.1.0

### Changed

- **The config is `.semantic-git.json`**, with a [JSON schema](https://marcllobet.github.io/semantic-git/schema.json):
  editors suggest types and values and flag mistakes. It's read with jq or node.
  `git semantic init` converts a `.semantic-git` text file; until then, it still
  works.
- The starter's descriptions are section titles (`Features`, `Bug fixes`), since
  changelogs use them as headings.

### Added

- **Each type can say which release it calls for:** `"release": "none" | "patch" |
  "minor" | "major"`. A breaking change is major.
- **Release tools read the same file**, each tested in CI with the real tool:
  - semantic-release: `{ "extends": "semantic-git/semantic-release" }` gives it the
    release of each type and the sections of the notes.
  - release-please: `lib/integrations/release-please.js` writes its
    `changelog-sections`.
  - commit-and-tag-version: `require("semantic-git/conventional-changelog")` gives it
    the sections of the changelog.
  - commitlint: `require("semantic-git/commitlint")` checks against your types.
- The GitHub Action says which release a pull request calls for, in the summary and
  as its `release` output.
- `git semantic init angular` starts with the 11 types of the Angular convention.
- Docs: *From commit to release*, and a guide page per release tool.
- `git semantic <type>` commits like `git <type>`: for a type that clashes with git
  (`git semantic merge`), or before `setup` has run.

### Changed

- **`git semantic init` is the whole starter configuration:** it creates
  `.semantic-git` (or keeps yours), adds `git semantic setup` to the `prepare` script
  of `package.json`, and prepares the clone. It can run again safely. After
  `npm install --save-dev semantic-git`, `npx git-semantic init` is the only step.
- `git semantic setup` adds a `git semantic` alias, so it works in a clone where
  `git-semantic` is only in `node_modules`.
- A new logo: six commits drawn as an S.

### Changed

- **The GitHub Action has no inputs.** `uses: MarcLlobet/semantic-git@v0` checks the
  commits and the title of a pull request, and fetches the commits it needs, so
  `actions/checkout` needs no `fetch-depth`. Remove `commits`, `title` and `range`
  from your workflow: they are no longer read.

### Changed

- **No built-in types.** A repository allows exactly the types its `.semantic-git`
  lists. Without the file, or with an empty `[types]`, there are no `git <type>`
  commands and every commit is rejected, with a message that says how to start.
  Before, both fell back to the ten types of the shipped file. To keep them, run
  `git semantic init` and uncomment the ones you use.
- `git semantic init` allows `feat` and `fix`, and lists the other usual types as
  comments.
- The example in the error message uses one of your types.

### Added

- An [Examples](https://marcllobet.github.io/semantic-git/examples.html) page that
  starts from a single type.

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
