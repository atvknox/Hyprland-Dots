#!/usr/bin/env bash
# wlogout (Power, Screen Lock, Suspend, etc)

# Check if wlogout is already running
if pgrep -x "wlogout" > /dev/null; then
    pkill -x "wlogout"
    exit 0
fi

# Launch wlogout with your exact working command
wlogout --css ~/.config/wlogout/style.css -b 6 -c 0 -r 0 -m 0 &
