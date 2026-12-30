#!/bin/bash
nmcli radio wifi on
~/.config/i3/scripts/sync_local_to_remote.sh
systemctl poweroff
