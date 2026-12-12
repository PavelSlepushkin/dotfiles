# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level directory is a package mirroring `$HOME`.
One branch for macOS and Linux: shared packages are identical, OS differences are either separate
packages or `$OSTYPE` checks inside the file.

| package | macOS | Linux | notes |
|---|:-:|:-:|---|
| zsh, bash, git, tmux, nvim, inputrc, alacritty, ghostty, mpv | ✓ | ✓ | shared |
| alacritty-macos / alacritty-linux | ✓ | ✓ | `~/.config/alacritty/os.toml` - stow one |
| ghostty-macos / ghostty-linux | ✓ | ✓ | `~/.config/ghostty/os` - stow one |
| rex | ✓ | | Rex terminal multiplexer `~/.config/rex/init.lua` (stow with `--no-folding`) |
| macos-wm, finicky | ✓ | | yabai, skhd, borders; browser picker |
| hypr, noctalia, chrome | | ✓ | Hyprland (incl. super+c/v copy/paste); Noctalia shell; chrome flags |
| i3 | | (✓) | legacy X11 |

## Install
```sh
git clone git@github.com:PavelSlepushkin/dotfiles.git ~/dotfiles && cd ~/dotfiles
# macOS (brew install stow)
stow zsh bash git tmux nvim inputrc alacritty alacritty-macos ghostty ghostty-macos mpv macos-wm finicky
# Linux
stow zsh bash git tmux nvim inputrc alacritty alacritty-linux ghostty ghostty-linux mpv hypr noctalia chrome
```
Per-machine git settings (e.g. email) go in `~/.gitconfig.local` (included by `.gitconfig`, not in repo).

Use `stow -n -v <pkg>` for a dry run, `stow -R <pkg>` after adding files, `stow -D <pkg>` to unlink.

## Key flow (same on both)
| action | macOS (skhd/yabai) | Linux (Hyprland) |
|---|---|---|
| terminal | cmd+Return | super+Return |
| quick (drop-down) terminal | cmd+` (ghostty) | super+` (ghostty) |
| focus window | alt+hjkl | alt+hjkl |
| swap window | shift+alt+hjkl | shift+alt+hjkl |
| warp window | ctrl+alt+hjkl | ctrl+alt+hjkl |
| toggle split / float | alt+t / shift+alt+t | alt+t / shift+alt+t |
| zoom | alt+m | alt+m |
| stack / cycle | ralt+s, alt+p/n, alt+[ ] | alt+s, alt+p/n, alt+[ ] |
| go to workspace N | cmd+N | super+N |
| move window to N | shift+alt+N | shift+alt+N |
| copy/paste | cmd+c/v | super+c/v (hyprland sendshortcut) |
