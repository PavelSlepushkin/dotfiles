#!/bin/sh
# Create (once) and attach the "floating" session: nvim on scratchpad (cursor on last line) on top (70%) + shell below (30%).
S=floating
F="$HOME/scratchpad.txt"
if ! tmux has-session -t "$S" 2>/dev/null; then
    tmux new-session -d -s "$S" -c "$HOME" "nvim + '$F'"
    tmux split-window -v -l 30% -t "$S" -c "$HOME"
    tmux select-pane -t "$S:.0"
fi
exec tmux attach -t "$S"
