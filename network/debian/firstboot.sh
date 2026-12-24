#!/bin/bash
# Runs at boot until it succeeds once. Log: journalctl -u firstboot
set -e
export HOME=/root LANG=C.UTF-8 LC_ALL=C.UTF-8

# Wait up to 2 min for the local git server
timeout 120 sh -c 'until curl -s -o /dev/null http://192.168.1.250:3000/; do sleep 3; done'

# Skip the clone if an earlier attempt already made it
if [ ! -d /home/jared/dotfiles/.git ]; then
    sudo -H -u jared git clone http://192.168.1.250:3000/jared/dotfiles.git /home/jared/dotfiles
fi

# Playbooks expect ~/Pictures to exist, and ~/.cache must not be created by root
sudo -H -u jared mkdir -p /home/jared/Pictures /home/jared/.cache
# display.yaml copies the wallpaper here; a server install may not have it
mkdir -p /usr/share/backgrounds

cd /home/jared/dotfiles/ansible
# hosts.yaml sets the local connection; group_vars/all.yaml sets the user/git vars
ansible-playbook -i hosts.yaml master.yaml

# The playbook runs as root, so hand its files back to jared
chown -R jared:jared /home/jared

# Mark as done so the service doesn't run again
touch /var/lib/firstboot-done
