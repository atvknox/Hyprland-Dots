#!/usr/bin/env bash

# Step 1: Choose Option via Rofi (hides search/input bar)
CHOICE=$(
printf "Audio (Cava)\nVideo (MPV)\nExit" |
rofi -dmenu \
    -i \
    -p "YT Streamer" \
    -lines 3 \
    -theme-str 'inputbar { enabled: false; }'
)

# Exit silently if Esc or Exit chosen
if [ "$CHOICE" = "Exit" ] || [ -z "$CHOICE" ]; then
    exit 0
fi

# Step 2: Ask for YouTube URL
URL=$(rofi -dmenu -p "Paste YT URL")

# Exit silently if Esc pressed or URL is empty
if [ $? -ne 0 ] || [ -z "$URL" ]; then
    exit 0
fi

# Step 3: Terminal Detection (Needed for Cava visualizer)
if command -v kitty &> /dev/null; then
    TERM_CMD="kitty -e"
elif command -v alacritty &> /dev/null; then
    TERM_CMD="alacritty -e"
elif command -v xfce4-terminal &> /dev/null; then
    TERM_CMD="xfce4-terminal -e"
elif command -v konsole &> /dev/null; then
    TERM_CMD="konsole -e"
elif command -v gnome-terminal &> /dev/null; then
    TERM_CMD="gnome-terminal --"
elif command -v xterm &> /dev/null; then
    TERM_CMD="xterm -e"
else
    notify-send "YT Streamer" "No supported terminal emulator found!"
    exit 1
fi

# Step 4: Stream Action based on choice
case "$CHOICE" in
    "Audio (Cava)")
        if ! command -v cava &> /dev/null; then
            notify-send "YT Streamer" "cava is not installed!"
            exit 1
        fi

        # Spawn terminal with cava + background headless mpv
        $TERM_CMD bash -c "
            # Start mpv silently in background without video window
            mpv --no-video '$URL' > /dev/null 2>&1 &
            MPV_PID=\$!

            # Ensure mpv process dies when cava or terminal is closed
            trap 'kill \$MPV_PID 2>/dev/null' EXIT

            echo 'Streaming audio with CAVA visualizer...'
            cava
        "
        ;;

    "Video (MPV)")
        # Stream video directly with MPV (No terminal needed)
        mpv --ytdl-format="bestvideo[height<=1080]+bestaudio/best" "$URL" &
        ;;
esac
