# TODO on the Linux machine

Repo is one branch for macOS + Linux. Linux side: Hyprland + Noctalia shell (bar, launcher, OSD,
calendar... all built in, like macOS - no waybar/rofi/avizo anymore). `hypr/.config/hypr/hyprland.conf`
in the repo was rewritten on the Mac to mirror skhd keys and was never run on Linux.
Delete items as you go, delete this file when done.

## 0. Get the repo
```sh
sudo dnf install stow            # or pacman/apt
git clone git@github.com:PavelSlepushkin/dotfiles.git ~/dotfiles   # if not there yet
cd ~/dotfiles && git pull
```

## 1. Back up everything that will be replaced
```sh
B=~/dotfiles-backup-$(date +%F); mkdir -p $B/.config
cp -a ~/.zshenv ~/.zsh ~/.bash_profile ~/.gitconfig ~/.inputrc ~/.tmux.conf ~/.tmux_vim_navigator.conf ~/.tmuxp $B/ 2>/dev/null
cp -a ~/.config/{hypr,noctalia,alacritty,nvim,chrome-flags.conf} $B/.config/ 2>/dev/null
cp -a ~/.local/state/noctalia $B/noctalia-state 2>/dev/null   # GUI settings (override config, see step 3)
```

## 2. Copy the live Linux-only configs INTO the repo (the machine is the source of truth)
```sh
cd ~/dotfiles
# Hyprland: whole dir (may contain hyprpaper/hypridle/hyprlock/monitors.conf too)
mkdir -p hypr/.config/hypr && cp ~/.config/hypr/*.conf hypr/.config/hypr/
# Noctalia: new package
mkdir -p noctalia/.config && cp -r ~/.config/noctalia noctalia/.config/
git status && git diff        # review what changed vs the repo
```
- [ ] `hyprland.conf`: `git diff` shows `+` = your live config, `-` = my Mac rewrite. Merge: keep your
      monitors / input / autostart / Noctalia lines, then re-apply the skhd-like binds you want
      (table in readme). Fastest: keep your file, cherry-pick the `ALT ...` / `SUPER, N` bind blocks from
      `git show HEAD:hypr/.config/hypr/hyprland.conf`.
- [ ] Fill the two `TODO` lines in hyprland.conf: Noctalia `exec-once` and the SUPER+SPACE launcher bind.
- [ ] Copy/paste: your live config has the Omarchy super+c/v binds (wherever they are - grep
      `sendshortcut` in `~/.config/hypr`); keep yours, drop my 3 `sendshortcut` lines if they duplicate.
      If you use Omarchy's other style (e.g. different keys), adjust `alacritty-linux` os.toml bindings.
- [ ] keyd no longer needed: `sudo systemctl disable --now keyd` (and remove it) if still installed.
- [ ] Not using chrome flags anymore? `git rm -r chrome`.

## 3. Replace live files with symlinks (stow)
```sh
cd ~/dotfiles
rm -rf ~/.config/hypr ~/.config/noctalia ~/.config/alacritty/alacritty.toml ~/.config/nvim \
       ~/.zshenv ~/.zsh/.zshenv ~/.zsh/.zshrc ~/.zsh/.p10k.zsh ~/.zsh/*.zsh ~/.zsh/completions \
       ~/.bash_profile ~/.gitconfig ~/.inputrc ~/.tmux.conf ~/.tmux_vim_navigator.conf ~/.tmux_floating.sh ~/.tmuxp
stow -n -v zsh bash git tmux nvim inputrc alacritty alacritty-linux hypr noctalia chrome   # dry run
stow       zsh bash git tmux nvim inputrc alacritty alacritty-linux hypr noctalia chrome
hyprctl reload && hyprctl configerrors
```
- [ ] Noctalia GUI settings are saved to `~/.local/state/noctalia/settings.toml` and override
      `~/.config/noctalia`. Either keep using the GUI (state stays out of the repo), or move what matters
      into the repo config and check with `noctalia config validate`. Verify paths for your Noctalia
      version: https://docs.noctalia.dev/noctalia/configuration/
- [ ] Zsh history lives in `~/.zsh/.histfile` - not touched above (only listed files are removed).

## 4. Machine-local bits (not in repo)
```sh
printf '[user]\n\temail = <personal email>\n' > ~/.gitconfig.local     # repo .gitconfig has work email
git clone https://github.com/alacritty/alacritty-theme ~/.config/alacritty/themes
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm        # then prefix+I in tmux
```
- [ ] Packages: `alacritty` (>= 0.14), `tmux`, `tmuxp`, `neovim`, `fzf`, `bat`, `git-delta`, `wl-clipboard`, JetBrainsMono Nerd Font

## 5. Checks
- [ ] Hyprland binds vs macOS (readme table); ALT+hjkl/p/n/s may shadow tmux/nvim keys - same as on Mac.
- [ ] Two monitors: `workspace = N, monitor:...` to mimic macOS (1-5 left, 6-7 right).
- [ ] Window rules were dropped from my rewrite (syntax changed): re-add from your live config if any.
- [ ] tmux copy (wl-copy), `ls` colours, alacritty font size.
- [ ] tmux `K` binding uses `pbcopy` (work vault) - won't work on Linux; drop or OS-guard.
- [ ] Commit from Linux, push.

## 6. Cleanup when happy
- [ ] Delete old branches: `git push origin --delete master arch fedora wsl`, local `git branch -D linux`.
- [ ] Optionally rename `macos` -> `main` (it is no longer mac-only).
