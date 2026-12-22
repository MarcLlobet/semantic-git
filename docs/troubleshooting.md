---
title: Troubleshooting
nav_order: 6
---

# Troubleshooting

- **`git: 'feat' is not a git command`**: the install folder isn't on your
  `PATH`. Run `command -v git-feat` to see. For the install script add
  `~/.local/bin`; for npm add its global `bin` folder.
- **`git test` (or another command) acts weird**: a git alias with the same name
  wins over `git-*` executables. Check `git config --get-regexp '^alias\.'`.
- **`nothing to commit`**: these commands wrap `git commit`, so stage something
  first or pass `-a`.
- **The hook blocks a commit you know is fine**: use `git commit --no-verify`
  this once, or run `git semantic hooks uninstall`.
- **Coming from the old alias version** (`git-functions.sh` / `.gitconfig`
  aliases)? Remove the `source …/git-functions.sh` line from your shell rc and
  the `alias.feat`, `alias.fix`, … entries from your git config
  (`git config --global --remove-section alias` if those are your only aliases).
  Aliases beat `git-*` executables, so leftovers will get in the way.
