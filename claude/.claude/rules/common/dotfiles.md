# Dotfiles and Stow

The user's configuration lives in `~/dotfiles`, managed with GNU Stow. Files in `~/.claude` that should persist across machines belong in the dotfiles repo, not as plain files in the home directory.

- Always link packages with `stow --restow --no-folding <package>` (run from `~/dotfiles`, target `~`). Only individual files are symlinked, never whole folders, so every addition is intentional.
- Run a dry run first (`-n -v`) and check the planned changes before applying.
- If a folder symlink exists from earlier folding, remove the link itself (not its contents), then restow.
- To change a stowed file, edit the source in `~/dotfiles`; never replace the symlink with a copy.
- Committing and pushing the dotfiles repo is the user's job (see `git-ownership.md`).
