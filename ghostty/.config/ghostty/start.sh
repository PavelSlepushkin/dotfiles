#!/bin/sh
# Ghostty startup command. Ghostty runs it as `exec -l <command>`, so it must be
# a single word: no `if ...; fi` inline in the config.
# Use the tmux "start" session when ~/.tmux_start.sh is stowed, else a login shell.
if [ -x "$HOME/.tmux_start.sh" ]; then
    exec "$HOME/.tmux_start.sh" --new-if-attached
fi
exec "${SHELL:-/bin/sh}" -l
