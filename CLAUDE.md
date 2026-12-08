# dotfiles

GNU Stow repo. Each top-level dir is a package whose contents mirror `$HOME`
(e.g. `zsh/.zsh/.zshrc` -> `~/.zsh/.zshrc`). Files in `$HOME` are symlinks into this repo.

- Edit files here (or through the symlinks), never replace a symlink with a regular file.
- After adding/removing files in a package run `stow -R <pkg>` from this directory.
- zsh uses `ZDOTDIR=$HOME/.zsh`: `~/.zshenv` (package `zsh`) sets it, there is no `~/.zshrc`.
- `~/.zsh` is a real directory (history, plugins, zcompdump live there, unmanaged); stow links per file.
- One branch for macOS and Linux (see readme package table). Shared files must work on both:
  put OS differences in `[[ $OSTYPE == darwin* ]]` checks (zsh/bash), `if-shell` (tmux), or a
  per-OS package (`alacritty-macos`/`alacritty-linux` provide `~/.config/alacritty/os.toml`).
- macOS only: `macos-wm` (yabai, skhd, borders), `finicky`. Linux only: `hypr` (Hyprland),
  `noctalia` (desktop shell, once copied from the Linux machine), `chrome`, `i3` (legacy).
  super+c/v copy/paste is done in hyprland.conf (Omarchy-style sendshortcut), not keyd.
- Hyprland keybindings mirror skhd; change both together.
- Per-machine git email lives in `~/.gitconfig.local`, not here.
- Work-related files (awsp, work functions, `_rcl`) are NOT in this repo: they live in the private repo
  `~/dotfiles-work` (package `zsh-work`, stowed with `stow -d ~/dotfiles-work -t ~ zsh-work`).
  `.zshrc` sources `~/.zsh/work/*.zsh` if present. Never commit work-related content here.

## Judgment

When asked whether something can be done (in ghostty, rex, tmux, Hyprland, ...), give a verdict,
not just an implementation. If it needs a lot of config or workarounds for little value, say so
plainly ("possible, but not worth it") and point to the tool or flow where it fits better.
