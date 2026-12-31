#!/usr/bin/env bash
set -Eeuo pipefail

STATE_ROOT="$HOME/.local/state/hyprland-dots"
STAMP_FILE="$STATE_ROOT/last-install"

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

[[ -f "$STAMP_FILE" ]] || die "No Hyprland-Dots installation state was found."
STAMP="$(<"$STAMP_FILE")"
BACKUP="$STATE_ROOT/backups/$STAMP"
MANIFEST="$BACKUP/config-manifest"
[[ -f "$MANIFEST" ]] || die "Backup manifest is missing: $MANIFEST"

printf 'This removes the installed Hyprland-Dots configs and restores the backup from %s.\n' "$STAMP"
read -r -p 'Continue? [y/N] ' answer
[[ "$answer" == [yY] || "$answer" == [yY][eE][sS] ]] || exit 0

while IFS=$'\t' read -r name had_backup; do
    [[ -n "$name" ]] || continue
    rm -rf -- "$HOME/.config/$name"
    if [[ "$had_backup" == 1 && -e "$BACKUP/configs/$name" ]]; then
        mkdir -p "$HOME/.config"
        mv -- "$BACKUP/configs/$name" "$HOME/.config/$name"
    fi
done < "$MANIFEST"

WALLPAPERS="$HOME/.local/share/hyprland-dots/wallpapers"
rm -rf -- "$WALLPAPERS"
if [[ -f "$BACKUP/wallpapers-had-backup" ]] &&
   [[ "$(<"$BACKUP/wallpapers-had-backup")" == 1 ]] &&
   [[ -e "$BACKUP/data/wallpapers" ]]; then
    mkdir -p "$(dirname "$WALLPAPERS")"
    mv -- "$BACKUP/data/wallpapers" "$WALLPAPERS"
fi

rm -f -- "$STAMP_FILE"
printf 'Configuration restored. Backup retained at %s\n' "$BACKUP"
printf 'Installed packages were not removed.\n'
