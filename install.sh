#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS=(hypr waybar rofi dunst quickshell wlogout kitty gtk-3.0 gtk-4.0 qt6ct nwg-look nwg-displays)
STATE_ROOT="$HOME/.local/state/hyprland-dots"
DATA_WALLPAPERS="$HOME/.local/share/hyprland-dots/wallpapers"

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
say() { printf '\n==> %s\n' "$*"; }

[[ -f "$ROOT/packages/official.txt" && -f "$ROOT/packages/aur.txt" ]] ||
    die "Run this installer from the Hyprland-Dots repository."

[[ -d "$ROOT/configs/hypr" && -d "$ROOT/configs/waybar" ]] ||
    die "Expected configs/ directory is missing."

[[ -f "$ROOT/wallpapers/Wallpaper-Dark.png" ]] ||
    die "wallpapers/Wallpaper-Dark.png is missing."

[[ -f /etc/arch-release ]] || die "This installer supports Arch Linux only."
command -v pacman >/dev/null || die "pacman was not found."

mapfile -t OFFICIAL < <(
    grep -Ev '^[[:space:]]*(#|$)' "$ROOT/packages/official.txt"
)
mapfile -t FONTS < <(
    grep -Ev '^[[:space:]]*(#|$)' "$ROOT/packages/fonts.txt"
)
mapfile -t AUR < <(
    grep -Ev '^[[:space:]]*(#|$)' "$ROOT/packages/aur.txt"
)

say "Installing official repository packages"
sudo pacman -Syu --needed "${OFFICIAL[@]}" "${FONTS[@]}"

AUR_HELPER=""
if command -v yay >/dev/null 2>&1; then
    AUR_HELPER="yay"
elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER="paru"
else
    say "No AUR helper found; building yay from the AUR"
    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT
    git clone https://aur.archlinux.org/yay.git "$TMP/yay"
    (
        cd "$TMP/yay"
        makepkg -si
    )
    command -v yay >/dev/null 2>&1 || die "yay installation did not complete."
    AUR_HELPER="yay"
fi

say "Installing AUR packages with $AUR_HELPER"
"$AUR_HELPER" -S --needed "${AUR[@]}"

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$STATE_ROOT/backups/$STAMP"
mkdir -p "$BACKUP/configs" "$STATE_ROOT"
: > "$BACKUP/config-manifest"
printf '%s\n' "$STAMP" > "$STATE_ROOT/last-install"

say "Backing up existing configuration directories"
for name in "${CONFIGS[@]}"; do
    target="$HOME/.config/$name"
    if [[ -e "$target" || -L "$target" ]]; then
        mv -- "$target" "$BACKUP/configs/$name"
        printf '%s\t1\n' "$name" >> "$BACKUP/config-manifest"
    else
        printf '%s\t0\n' "$name" >> "$BACKUP/config-manifest"
    fi
done

if [[ -e "$DATA_WALLPAPERS" || -L "$DATA_WALLPAPERS" ]]; then
    mkdir -p "$BACKUP/data"
    mv -- "$DATA_WALLPAPERS" "$BACKUP/data/wallpapers"
    printf '1\n' > "$BACKUP/wallpapers-had-backup"
else
    printf '0\n' > "$BACKUP/wallpapers-had-backup"
fi

say "Deploying configuration directories"
mkdir -p "$HOME/.config"
for name in "${CONFIGS[@]}"; do
    [[ -d "$ROOT/configs/$name" ]] || continue
    cp -a -- "$ROOT/configs/$name" "$HOME/.config/$name"
done

say "Deploying wallpapers"
mkdir -p "$DATA_WALLPAPERS"
cp -a -- "$ROOT/wallpapers/." "$DATA_WALLPAPERS/"

say "Expanding @HOME@ placeholders"
python - "$HOME/.config" "${CONFIGS[@]}" <<'PY'
from pathlib import Path
import sys

home = str(Path.home())
config_root = Path(sys.argv[1])
for name in sys.argv[2:]:
    root = config_root / name
    if not root.exists():
        continue
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        try:
            data = path.read_text()
        except (UnicodeDecodeError, OSError):
            continue
        if "@HOME@" in data:
            path.write_text(data.replace("@HOME@", home))
PY

fc-cache -f >/dev/null 2>&1 || true

say "Installation complete"
printf 'Backup: %s\n' "$BACKUP"
printf 'Wallpaper directory: %s\n' "$DATA_WALLPAPERS"
printf 'Run ./uninstall.sh to restore the previous configuration.\n'
