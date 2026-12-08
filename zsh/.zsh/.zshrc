# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zsh/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#   source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
# fi

# Lines configured by zsh-newuser-install
HISTFILE=$ZDOTDIR/.histfile
HISTSIZE=100000
SAVEHIST=100000

# some useful options (man zshoptions)
# setopt autocd extendedglob nomatch menucomplete
# setopt interactive_comments
stty stop undef		# Disable ctrl-s to freeze terminal.
stty -ixon
zle_highlight=('paste:none')

# beeping is annoying
unsetopt BEEP
# no need of cd ,  '..' will work
setopt autocd
# leading space - no add to history
setopt histignorespace
# remove duplicates from history
setopt histignorealldups
# share history between sessions - useful for tmux
setopt sharehistory
# keep secret-looking commands out of $HISTFILE (return 2: kept in this session's history only)
_hist_no_secrets() {
  emulate -L zsh
  local line=${1%%$'\n'}
  if [[ $line == *(AWS_SECRET_ACCESS_KEY|AWS_SESSION_TOKEN|_TOKEN=|_API_KEY=|PASSWORD=|password=|Authorization:|PRIVATE-TOKEN|X-Vault-Token)* ]] ||
     [[ $line =~ '(AKIA|ASIA)[0-9A-Z]{16}|glpat-|hvs\.|eyJ[A-Za-z0-9_-]{10,}\.|atlasv1\.|sk-[A-Za-z0-9_-]{20,}' ]]; then
    return 2
  fi
}
autoload -Uz add-zsh-hook && add-zsh-hook zshaddhistory _hist_no_secrets
# Claude Code writes bash-style commands; make zsh treat globs and '=' like bash does
if [[ -n $CLAUDECODE ]]; then
  setopt no_nomatch   # an unmatched glob stays as literal text instead of aborting
  unsetopt equals     # '=word' is not expanded to a command path
fi

# my completions
fpath=(~/.zsh/completions $fpath)

# The following lines were added by compinstall
autoload -Uz compinit
compinit
# End of lines added by compinstall
_comp_options+=(globdots)
# PATH
export PATH=${KREW_ROOT:-$HOME/.krew}/bin:$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH
# OS-specific
if [[ $OSTYPE == darwin* ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
  export PATH=/opt/homebrew/opt/openjdk@11/bin:$PATH
fi

# source $ZDOTDIR/prompt.zsh
source $ZDOTDIR/vim-mode.zsh
source $ZDOTDIR/aliases.zsh
source $ZDOTDIR/functions.zsh
# work-specific (functions, awsp): separate private repo ~/dotfiles-work, package zsh-work
for f in $ZDOTDIR/work/*.zsh(N); do source $f; done
# vault 
export VAULT_ADDR=https://vault.core.aws.kyriba.com 
#Plugins
# fzf-tab: Tab completion opens an fzf picker; must load after compinit, before autosuggestions
zsh_add_plugin "Aloxaf/fzf-tab"
zstyle ':completion:*' menu no
zsh_add_plugin "zsh-users/zsh-autosuggestions"
zsh_add_plugin "zsh-users/zsh-syntax-highlighting"
zsh_add_plugin "romkatv/powerlevel10k"

#fzf
source <(fzf --zsh)
# eval "$(fzf --zsh)"
# [ -f $ZDOTDIR/.fzf.zsh ] && source $ZDOTDIR/.fzf.zsh
#source /usr/share/doc/fzf/examples/key-bindings.zsh
#source /etc/zsh_command_not_found

#Completions
[[ $commands[kubectl] ]] && source <(kubectl completion zsh)
[[ $commands[task] ]] && eval "$(task --completion zsh)"

# To customize prompt, run `p10k configure` or edit ~/.zsh/.p10k.zsh.
[[ ! -f ~/.zsh/.p10k.zsh ]] || source ~/.zsh/.p10k.zsh

#ghostty quick_terminal
if [[ "$GHOSTTY_QUICK_TERMINAL" == "1" ]]; then
  # Everforest Dark variants (pick one):
   printf '\e]11;#1e2326\a'  # bg_dim (subtly darker than standard Medium)
fi
