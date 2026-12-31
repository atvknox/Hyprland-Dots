#!/usr/bin/env bash

# Directories
MUSIC_DIR="$HOME/Music"
VIDEO_DIR="$HOME/Videos"

mkdir -p "$MUSIC_DIR" "$VIDEO_DIR"

# Step 1: Choose Option via Rofi (hides search/input bar)
CHOICE=$(
printf "Audio (MP3)\nVideo (Best Quality)\nExit" |
rofi -dmenu \
    -i \
    -p "YT Downloader" \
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

# Step 3: Terminal Detection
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
    notify-send "YT Downloader" "No supported terminal emulator found!"
    exit 1
fi

# Step 4: Build yt-dlp arguments based on selection
case "$CHOICE" in
    "Audio (MP3)")
        OUT_DIR="$MUSIC_DIR"
        FLAGS="-x --audio-format mp3"
        ;;
    "Video (Best Quality)")
        OUT_DIR="$VIDEO_DIR"
        FLAGS="-f 'bv*[height<=1080]+ba/b'"
        ;;
esac

# Step 5: Run yt-dlp inside the terminal emulator directly
$TERM_CMD bash -c "
echo '=== Starting Download ==='
echo 'URL: $URL'
echo 'Output Directory: $OUT_DIR'
echo '----------------------------------------'

yt-dlp $FLAGS --embed-thumbnail --add-metadata -o '$OUT_DIR/%(title)s.%(ext)s' '$URL'
STATUS=\$?

echo '----------------------------------------'
if [ \$STATUS -eq 0 ]; then
    echo 'Download finished successfully!'
    notify-send 'YT Downloader' 'Download finished successfully!'
else
    echo 'Download failed!'
    notify-send 'YT Downloader' 'Download failed.'
fi

echo
read -p 'Press Enter to exit...' key
"
