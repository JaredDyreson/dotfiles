#!/usr/bin/env bash

set -uo pipefail

MINT_USER=root

# NOTE: required applications to use the automated installation
apt update && apt upgrade -y && apt install ansible git openssh-server -y

ansible-playbook -i localhost, \
        -c local \
        -e ansible_user="$MINT_USER" \
        -e user_home="/home/$MINT_USER" \
        ansible/development/neovim.yaml 
