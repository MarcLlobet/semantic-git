---
title: Troubleshooting
---

# Troubleshooting

- **`No commit types are allowed yet`**: the repo has no `.semantic-git.json`, or
  its `types` are empty. semantic-git has no types of its own: run
  `npx git-semantic init` (it allows `feat` and `fix`), or list yours, then
  `git semantic setup`.
- **`git: 'feat' is not a git command`**: the repo hasn't been prepared, or `feat`
  isn't in your `types`. Run `git semantic setup` (it belongs in your
  `prepare` script) and check `git semantic types`. If `git semantic` itself isn't
  found, the install folder isn't on your `PATH`: run `command -v git-semantic`;
  for the install script add `~/.local/bin`, for a global npm install add its
  global `bin` folder.
- **A commit isn't checked**: the hook only exists after `git semantic setup`, and
  it stays quiet if the semantic-git install it points to was removed. Run `setup`
  again after reinstalling or moving the package.
- **`git test` (or another command) acts weird**: a git alias with the same name
  wins over `git-*` executables. Check `git config --get-regexp '^alias\.'`.
- **`is not valid JSON`**: a comma or a quote is missing in `.semantic-git.json`.
  Your editor points at it, thanks to the `$schema` line.
- **`reading .semantic-git.json needs jq or node`**: install one of them.
- **`nothing to commit`**: these commands wrap `git commit`, so stage something
  first or pass `-a`.
- **The hook blocks a commit you know is fine**: use `git commit --no-verify`
  this once, or run `git semantic hooks uninstall`.
- **Coming from the old alias version** (`git-functions.sh` / `.gitconfig`
  aliases)? Remove the `source …/git-functions.sh` line from your shell rc and
  the `alias.feat`, `alias.fix`, … entries from your git config
  (`git config --global --remove-section alias` if those are your only aliases).
  Aliases beat `git-*` executables, so leftovers will get in the way.
