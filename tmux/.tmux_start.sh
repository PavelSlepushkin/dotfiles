#!/bin/sh
# Create (once) and attach/switch to the "start" tmux session.
# Pass --new-if-attached (used by Ghostty) to open a fresh session when "start" already has a client.
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! command -v tmux >/dev/null 2>&1; then
    exec "${SHELL:-/bin/sh}" -l
fi

S=start
if ! tmux has-session -t "=$S" 2>/dev/null; then
    tmux new-session -d -s "$S" -n notes -c "$HOME"
    tmux send-keys -t "=$S:notes" "cd ~/notes" Enter
    tmux new-window -t "=$S" -n git -c "$HOME/git"
    tmux new-window -t "=$S" -n cmds -c "$HOME"
    tmux select-window -t "=$S:cmds"
fi

if [ "$1" = "--new-if-attached" ] && [ -n "$(tmux list-clients -t "=$S" 2>/dev/null)" ]; then
    exec tmux new-session
fi

if [ -n "$TMUX" ]; then
    exec tmux switch-client -t "=$S"
fi
exec tmux attach-session -t "=$S"
