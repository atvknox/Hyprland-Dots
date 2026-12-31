#!/bin/bash

if pgrep -x quickshell > /dev/null; then
    pkill -x quickshell
else
    quickshell -p "$HOME/.config/quickshell/shell.qml" &
fi
