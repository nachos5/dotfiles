#!/usr/bin/env bash

set -euo pipefail

notes_dir="$HOME/github/notes"
cd -- "$notes_dir"

# The agent is the window "notes" of the tmux session "global", which Work
# keeps for tools and shows without its sidebar. This terminal gets its own
# view of that window. Closing the terminal detaches; the agent keeps running.
# If the window ended (or after a reboot), resume the latest notes conversation.
exec "$HOME/.local/bin/work" global notes -c "$notes_dir" -- \
    "$(command -v codex)" resume --last -c check_for_update_on_startup=false
