#!/usr/bin/env bash

wallDIR="$HOME/Pictures/wallpapers"
SCRIPTSDIR="$HOME/.config/hypr/scripts"

FPS=60
TYPE="any"
DURATION=2
BEZIER=".43,1.19,1,.4"

AWWW_PARAMS=(
    --transition-fps "$FPS"
    --transition-type "$TYPE"
    --transition-duration "$DURATION"
    --transition-bezier "$BEZIER"
)

rofi_theme="$HOME/.config/rofi/config-wallpaper.rasi"

focused_monitor=$(hyprctl monitors -j |
    jq -r '.[] | select(.focused == true) | .name' |
    head -n1)

[[ -z "$focused_monitor" || "$focused_monitor" == "null" ]] &&
    focused_monitor=$(hyprctl monitors -j | jq -r '.[0].name')

mapfile -d '' PICS < <(
    find -L "$wallDIR" -type f \( \
        -iname "*.jpg" -o \
        -iname "*.jpeg" -o \
        -iname "*.png" -o \
        -iname "*.gif" -o \
        -iname "*.bmp" -o \
        -iname "*.tiff" -o \
        -iname "*.webp" -o \
        -iname "*.mp4" -o \
        -iname "*.mkv" -o \
        -iname "*.mov" -o \
        -iname "*.webm" \
    \) -print0
)

(( ${#PICS[@]} == 0 )) && {
    notify-send "Wallpaper error" "No wallpapers found in $wallDIR"
    exit 1
}

RANDOM_PIC="${PICS[RANDOM % ${#PICS[@]}]}"
RANDOM_NAME=". random"

menu() {
    printf "%s\0icon\x1f%s\n" "$RANDOM_NAME" "$RANDOM_PIC"

    while IFS= read -r pic; do
        name="$(basename "$pic")"

        case "$name" in
            *.gif|*.GIF)
                cache="$HOME/.cache/gif_preview/${name}.png"
                mkdir -p "$HOME/.cache/gif_preview"

                if [[ ! -f "$cache" ]]; then
                    magick "$pic[0]" -resize 1920x1080 "$cache"
                fi

                printf "%s\0icon\x1f%s\n" "$name" "$cache"
                ;;

            *.mp4|*.MP4|*.mkv|*.MKV|*.mov|*.MOV|*.webm|*.WEBM)
                cache="$HOME/.cache/video_preview/${name}.png"
                mkdir -p "$HOME/.cache/video_preview"

                if [[ ! -f "$cache" ]]; then
                    ffmpeg -v error -y \
                        -ss 00:00:01 \
                        -i "$pic" \
                        -frames:v 1 \
                        "$cache"
                fi

                printf "%s\0icon\x1f%s\n" "$name" "$cache"
                ;;

            *)
                printf "%s\0icon\x1f%s\n" "${name%.*}" "$pic"
                ;;
        esac
    done < <(printf '%s\n' "${PICS[@]}" | sort)
}

kill_wallpapers() {
    awww kill 2>/dev/null || true
    pkill -x mpvpaper 2>/dev/null || true
    pkill -x swaybg 2>/dev/null || true
    pkill -x hyprpaper 2>/dev/null || true
}

start_awww() {
    if ! pgrep -x awww-daemon >/dev/null; then
        awww-daemon --format xrgb &
        sleep 0.5
    fi
}

apply_image() {
    local image="$1"

    kill_wallpapers
    start_awww

    awww img \
        -o "$focused_monitor" \
        "${AWWW_PARAMS[@]}" \
        "$image"

    if [[ -x "$SCRIPTSDIR/WallustSwww.sh" ]]; then
        "$SCRIPTSDIR/WallustSwww.sh" "$image"
    fi

    sleep 2

    if [[ -x "$SCRIPTSDIR/Refresh.sh" ]]; then
        "$SCRIPTSDIR/Refresh.sh"
    fi
}

apply_video() {
    local video="$1"

    if ! command -v mpvpaper >/dev/null; then
        notify-send "Wallpaper error" "mpvpaper is not installed"
        return 1
    fi

    kill_wallpapers

    mpvpaper '*' \
        -o "load-scripts=no no-audio --loop" \
        "$video" &
}

main() {
    local choice
    local selected_file

    choice="$(menu | rofi -i -dmenu \
        -config "$rofi_theme")"

    [[ -z "$choice" ]] && exit 0

    if [[ "$choice" == "$RANDOM_NAME" ]]; then
        selected_file="$RANDOM_PIC"
    else
        selected_file="$(
            find "$wallDIR" \
                -type f \
                -iname "$(basename "$choice")" \
                -print -quit
        )"

        if [[ -z "$selected_file" ]]; then
            selected_file="$(
                find "$wallDIR" \
                    -type f \
                    -iname "$(basename "$choice").*" \
                    -print -quit
            )"
        fi
    fi

    [[ -z "$selected_file" ]] && exit 1

    case "$selected_file" in
        *.mp4|*.MP4|*.mkv|*.MKV|*.mov|*.MOV|*.webm|*.WEBM)
            apply_video "$selected_file"
            ;;
        *)
            apply_image "$selected_file"
            ;;
    esac
}

main
