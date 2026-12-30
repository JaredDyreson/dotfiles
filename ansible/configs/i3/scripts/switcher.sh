if [ -z "$TS_FLOAT" ]; then
    TS_FLOAT=1 exec alacritty \
        --class floating-tss,floating-tss \
        --title "Switch Tailnet" \
        -o "window.dimensions.columns=80" \
        -o "window.dimensions.lines=20" \
        -e "$0" "$@"
fi

sudo -v || exit 1

acct=$(sudo tailscale switch --list | tail -n +2 | fzf --header='Switch tailnet' \
  | awk '{sub(/\*$/,"",$3); print $3}')

if [ -n "$acct" ]; then
    sudo tailscale switch "$acct"
fi
