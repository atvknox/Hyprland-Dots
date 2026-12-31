#!/bin/bash

if pgrep -x quickshell > /dev/null || pgrep -x qs > /dev/null; then
    exit 0
fi

quickshell -p "$HOME/.config/quickshell/shell.qml" &
