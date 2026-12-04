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
