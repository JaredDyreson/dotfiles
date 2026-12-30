#!/bin/bash
exec alacritty -e tmux new-session -s "$(python3 $HOME/.config/i3/scripts/generate_random_name.py)"
