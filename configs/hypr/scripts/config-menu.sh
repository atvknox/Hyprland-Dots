#!/usr/bin/env bash

# If using a terminal editor, specify the terminal emulator first:
EDITOR_CMD="kitty -e nano"

# Directory containing my Hyprland configs
CONFIG_DIR="$HOME/.config/hypr"

# List of files I want to show in the Rofi menu (Label : Filename)
declare -A CONFIGS=(
  ["Decorations"]="decorations.lua"
  ["Keybinds"]="keybinds.lua"
  ["Settings"]="settings.lua"
  ["Monitors"]="monitors.conf"
  ["Window Rules"]="windowrules.lua"
  ["Autostart"]="autostart.lua"
  ["Environment"]="env.lua"
  ["Hypridle"]="hypridle.conf"
  ["Hyprlock"]="hyprlock.conf"
  ["Application Style"]="application-style.conf"
)

# Format menu choices for Rofi
CHOICES=$(printf "%s\n" "${!CONFIGS[@]}" | sort)

# Show Rofi menu and capture selection
SELECTION=$(echo "$CHOICES" | rofi -dmenu -i -p "Hypr Settings")

# Open selected file if a choice was made
if [ -n "$SELECTION" ]; then
  FILE="${CONFIGS[$SELECTION]}"
  $EDITOR_CMD "$CONFIG_DIR/$FILE"
fi
