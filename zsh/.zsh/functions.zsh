# Function to source files if they exist
function zsh_add_file() {
    [ -f "$ZDOTDIR/$1" ] && source "$ZDOTDIR/$1"
}

function zsh_add_plugin() {
    PLUGIN_NAME=$(echo $1 | cut -d "/" -f 2)
    if [ -d "$ZDOTDIR/plugins/$PLUGIN_NAME" ]; then 
        # For plugins
        zsh_add_file "plugins/$PLUGIN_NAME/$PLUGIN_NAME.plugin.zsh" || \
        zsh_add_file "plugins/$PLUGIN_NAME/$PLUGIN_NAME.zsh" || \
        zsh_add_file "plugins/$PLUGIN_NAME/$PLUGIN_NAME.zsh-theme"
    else
        git clone "https://github.com/$1.git" "$ZDOTDIR/plugins/$PLUGIN_NAME"
    fi
}

function zsh_add_completion() {
    PLUGIN_NAME=$(echo $1 | cut -d "/" -f 2)
    if [ -d "$ZDOTDIR/plugins/$PLUGIN_NAME" ]; then 
        # For completions
		completion_file_path=$(ls $ZDOTDIR/plugins/$PLUGIN_NAME/_*)
		fpath+="$(dirname "${completion_file_path}")"
        zsh_add_file "plugins/$PLUGIN_NAME/$PLUGIN_NAME.plugin.zsh"
    else
        git clone "https://github.com/$1.git" "$ZDOTDIR/plugins/$PLUGIN_NAME"
		fpath+=$(ls $ZDOTDIR/plugins/$PLUGIN_NAME/_*)
		rm $ZDOTDIR/.zccompdump
    fi
	completion_file="$(basename "${completion_file_path}")"
	if [ "$2" = true ] && compinit "${completion_file:1}"
}

function set_tmux_pane_name_k8sconfig() {
    [[ -v KUBECONFIG ]] || return 0
    local name=${KUBECONFIG:t:r}
    if [[ -n $REX_BLOCK ]]; then
        # Rex: label is per pane; only call rex when the name changed
        [[ $name == $_k8s_last_block_label ]] && return 0
        _k8s_last_block_label=$name
        rex block rename "$REX_BLOCK" "$name" &>/dev/null
    elif [[ -n $TMUX ]]; then
        tmux rename-window "$name"
    fi
}
typeset -a precmd_functions
# append the function to our array of precmd functions
precmd_functions+=(set_tmux_pane_name_k8sconfig)

# [k]ube [c]onfig: switch KUBECONFIG to an existing ~/.kube/<name>.yaml
# (rcl fetches a fresh one from rancher; kc only reuses what is there).
#   kc            fzf picker, newest first, preview shows age and API server
#   kc ie1 prd    picker pre-filtered; a single match is taken without the picker
#   kc -          back to the previous kubeconfig
# Alt+k runs the picker from the command line (rex/tmux prefix+e send Alt+k).
function _kc_pick() {
    local -a names=( ~/.kube/*.yaml(N.om:t:r) )
    names=( ${names:#--*} )
    print -rl -- $names |
        fzf --query "$*" --select-1 --exit-0 --height 40% --reverse \
            --preview 'f=~/.kube/{}.yaml; date -r "$f" "+%F %R"; grep -m1 "server:" "$f"'
}

function kc() {
    local name
    if [[ $1 == - ]]; then
        name=${_KC_PREV:?no previous kubeconfig}
    else
        name=$(_kc_pick "$@")
        if [[ -z $name ]]; then
            [[ -n $* ]] && print -u2 "kc: no kubeconfig matches '$*'; fetch it with: rcl $*"
            return 1
        fi
    fi
    [[ -v KUBECONFIG ]] && _KC_PREV=${KUBECONFIG:t:r}
    export KUBECONFIG=~/.kube/$name.yaml
}

function _kc_widget() {
    kc && set_tmux_pane_name_k8sconfig
    zle reset-prompt
}
zle -N _kc_widget
bindkey -M viins '^[k' _kc_widget
bindkey -M vicmd '^[k' _kc_widget

# grep1
function grep1() {
    awk -v pattern="${1:?pattern is empty}" 'NR==1 || $0~pattern' "${2:-/dev/stdin}";
}

# Claude session for quick checks (infra, k8s) outside any repo.
# Runs in a subshell so the caller's cwd is untouched; args pass through (-c, -r, prompt).
function cq() {
  ( cd ~/claude-scratch && claude "$@" )
}

# Start (or attach/switch to) the default "start" tmux session.
function ts() {
  ~/.tmux_start.sh "$@"
}
