# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level directory is a package mirroring `$HOME`.

## Install
```sh
brew install stow
git clone git@github.com:PavelSlepushkin/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow zsh git tmux nvim alacritty finicky inputrc bash macos-wm   # i3 on Linux only
```

Use `stow -n -v <pkg>` for a dry run, `stow -R <pkg>` after adding files, `stow -D <pkg>` to unlink.
