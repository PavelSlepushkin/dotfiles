# dotfiles

GNU Stow repo. Each top-level dir is a package whose contents mirror `$HOME`
(e.g. `zsh/.zsh/.zshrc` -> `~/.zsh/.zshrc`). Files in `$HOME` are symlinks into this repo.

- Edit files here (or through the symlinks), never replace a symlink with a regular file.
- After adding/removing files in a package run `stow -R <pkg>` from this directory.
- zsh uses `ZDOTDIR=$HOME/.zsh`: `~/.zshenv` (package `zsh`) sets it, there is no `~/.zshrc`.
- `~/.zsh` is a real directory (history, plugins, zcompdump live there, unmanaged); stow links per file.
- `macos-wm` = yabai, skhd, borders; `i3` is for Linux only.
- Packages: bash, zsh, git, tmux, nvim, alacritty, finicky, i3, inputrc, macos-wm.
- Work-related files (awsp, work functions, `_rcl`) are NOT in this repo: they live in the private repo
  `~/dotfiles-work` (package `zsh-work`, stowed with `stow -d ~/dotfiles-work -t ~ zsh-work`).
  `.zshrc` sources `~/.zsh/work/*.zsh` if present. Never commit work-related content here.
