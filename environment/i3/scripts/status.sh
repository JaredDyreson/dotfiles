#!/bin/bash

# i3bar JSON protocol output with color support

print_header() {
    echo '{"version":1}'
    echo '['
}

# Build a JSON block
json_block() {
    local text="$1"
    local color="$2"
    printf '{"full_text":"%s","color":"%s"}' "$text" "$color"
}

get_net_block() {
    local wifi_iface="" wifi_up=false
    local eth_iface="" eth_up=false

    while IFS= read -r iface; do
        wifi_iface="$iface"
        ip link show "$iface" 2>/dev/null | grep -q "state UP" && wifi_up=true
    done < <(ip link show | awk -F': ' '/^[0-9]+: wl/{print $2}')

    while IFS= read -r iface; do
        eth_iface="$iface"
        ip link show "$iface" 2>/dev/null | grep -q "state UP" && eth_up=true
    done < <(ip link show | awk -F': ' '/^[0-9]+: (eth|en)/{print $2}')

    # Ethernet takes priority when up
    if $eth_up; then
        json_block "E: UP" "#00FF00"
    elif [ -n "$eth_iface" ]; then
        # Ethernet exists but is down; show wireless if up
        if $wifi_up; then
            json_block "W: UP" "#00FF00"
        elif [ -n "$wifi_iface" ]; then
            json_block "E: DOWN" "#FF0000"
        else
            json_block "E: DOWN" "#FF0000"
        fi
    elif $wifi_up; then
        json_block "W: UP" "#00FF00"
    elif [ -n "$wifi_iface" ]; then
        json_block "W: DOWN" "#FF0000"
    else
        json_block "NET: DOWN" "#FF0000"
    fi
}

is_docked() {
    xrandr --query 2>/dev/null | grep -q "^DP-1 connected.*[0-9]x[0-9]"
}

get_battery_block() {
    is_docked && return

    local bat_path=""
    for p in /sys/class/power_supply/BAT*; do
        [ -f "$p/capacity" ] && bat_path="$p" && break
    done
    [ -z "$bat_path" ] && return

    local capacity
    capacity=$(cat "$bat_path/capacity" 2>/dev/null) || return
    local status
    status=$(cat "$bat_path/status" 2>/dev/null)

    local filled=$(( capacity / 10 ))
    local bar=""
    for ((i = 0; i < 10; i++)); do
        [ $i -lt $filled ] && bar="${bar}#" || bar="${bar} "
    done

    local prefix=" "
    [ "$status" = "Charging" ] && prefix="+"
    [ "$status" = "Full" ] && prefix="~"

    local color="#FFFFFF"
    [ "$capacity" -le 20 ] && color="#FF0000"
    [ "$capacity" -le 50 ] && [ "$capacity" -gt 20 ] && color="#FFFF00"

    json_block "BAT:${prefix}[${bar}] ${capacity}%" "$color"
}

get_time_block() {
    json_block "$(date '+%Y-%m-%d %H:%M:%S')" "#FFFFFF"
}

print_header

while true; do
    net=$(get_net_block)
    bat=$(get_battery_block)
    time=$(get_time_block)

    if [ -n "$bat" ]; then
        echo "[${net},${bat},${time}],"
    else
        echo "[${net},${time}],"
    fi

    sleep 1
done
