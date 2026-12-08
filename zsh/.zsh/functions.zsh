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

# extrakto-style word picker (ctrl+b>tab / ctrl+b>shift+tab in ghostty/config and rex init.lua):
# the terminal types the path of a scrollback dump at the prompt, then sends ^X^X i / ^X^X y.
# The widget takes the path back off the command line, fzf-picks a word (newest output
# first) and inserts it, or copies it to the clipboard.
function _extract_words() {
    awk '{ l[NR] = $0 } END {
        for (i = NR; i > 0; i--) {
            n = split(l[i], w, /[ \t]+/)
            for (j = 1; j <= n; j++) {
                x = w[j]
                gsub(/^[^[:alnum:]\/~.$_-]+/, "", x); gsub(/[^[:alnum:]\/_-]+$/, "", x)
                if (length(x) >= 3 && x ~ /[[:alnum:]]/ && !seen[x]++) print x
            }
        }
    }' "$1"
}
function _extract_widget() {
    local -a toks=(${(z)LBUFFER})
    local raw=$toks[-1] word
    local file=${(Q)raw}
    [[ -f $file ]] || return
    LBUFFER=${LBUFFER%$raw}
    word=$(_extract_words "$file" | fzf --height=40% --reverse --prompt="${WIDGET#_extract_}> ")
    rm -f -- "$file"
    if [[ -n $word ]]; then
        if [[ $WIDGET == _extract_copy ]]; then
            if [[ $OSTYPE == darwin* ]]; then print -rn -- $word | pbcopy
            else print -rn -- $word | wl-copy; fi
        else
            LBUFFER+=$word
        fi
    fi
    zle reset-prompt
}
zle -N _extract_insert _extract_widget
zle -N _extract_copy _extract_widget
bindkey -M viins '^X^Xi' _extract_insert
bindkey -M vicmd '^X^Xi' _extract_insert
bindkey -M viins '^X^Xy' _extract_copy
bindkey -M vicmd '^X^Xy' _extract_copy

# [k]ube [cert]: show the certificate of a TLS secret (first cert of tls.crt)
#   kcert <secret> [-n ns]
function kcert() {
    kubectl get secret "$@" -o jsonpath='{.data.tls\.crt}' | base64 -d |
        openssl x509 -noout -subject -issuer -dates -ext subjectAltName
}
