#!/bin/sh
# Auto-detect docking station and apply appropriate display configuration

# Check if DP-1 (dock monitor) is connected
if xrandr | grep "^DP-1 connected" > /dev/null; then
    # Docked - run docked configuration
    ~/.screenlayout/docked.sh
else
    # Undocked - use laptop screen with HiDPI scaling
    ~/.screenlayout/undocked.sh
fi
