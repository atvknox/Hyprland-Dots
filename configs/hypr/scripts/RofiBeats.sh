#!/usr/bin/env bash
mDIR="$HOME/Music/"
iDIR="$HOME/.config/swaync/icons"
rofi_theme="$HOME/.config/rofi/config-rofi-Beats.rasi"
rofi_theme_menu="$HOME/.config/rofi/config-rofi-Beats-menu.rasi"
music_list="$HOME/.config/rofi/online_music.list"

# Terminal visualizer (CHANGE HERE if not using kitty)
TERMINAL="kitty"

mkdir -p "$(dirname "$music_list")"
[[ -f "$music_list" ]] || touch "$music_list"

# Notifications
notification() {
  notify-send -u normal -i "$iDIR/music.png" "$@"
}

# Check if mpv is playing
music_playing() {
  pgrep -x "mpv" >/dev/null
}

# Kill cava session
kill_cava() {
  pkill -x cava 2>/dev/null
}

# Stop mpv but not mpvpaper
stop_music() {
  kill_cava

  mpv_pids=$(pgrep -x mpv)

  if [ -n "$mpv_pids" ]; then
    mpvpaper_pid=$(ps aux | grep -- 'unique-wallpaper-process' | grep -v 'grep' | awk '{print $2}')

    for pid in $mpv_pids; do
      if ! echo "$mpvpaper_pid" | grep -q "$pid"; then
        kill -9 "$pid" || true
      fi
    done

    notification "Music stopped"
  fi
}

# Load local music list
populate_local_music() {
  local_music=()
  filenames=()

  while IFS= read -r file; do
    local_music+=("$file")
    filenames+=("$(basename "$file")")
  done < <(find -L "$mDIR" -type f \( -iname "*.mp3" -o -iname "*.flac" -o -iname "*.wav" -o -iname "*.ogg" -o -iname "*.mp4" \))
}

# Play selected local music
play_local_music() {
  populate_local_music

  choice=$(
    printf "%s\n" "${filenames[@]}" |
      rofi -i -dmenu -config "$rofi_theme" \
        -theme-str 'entry { placeholder: " Choose Local Music"; }'
  )

  [[ -z "$choice" ]] && exit 1

  for ((i = 0; i < "${#filenames[@]}"; ++i)); do
    if [[ "${filenames[$i]}" = "$choice" ]]; then
      music_playing && stop_music

      notification "Now Playing:" "$choice"

      "$TERMINAL" --class cava-visualizer -e cava &
      mpv --no-video --playlist-start="$i" --loop-playlist "${local_music[@]}"

      break
    fi
  done
}

# Shuffle local directory
shuffle_local_music() {
  music_playing && stop_music
  notification "Shuffle Play local music"

  "$TERMINAL" --class cava-visualizer -e cava &
  mpv --no-video --shuffle --loop-playlist "$mDIR"
}

# Play selected online music
play_online_music() {
  if [[ ! -s "$music_list" ]]; then
    notify-send -u low -i "$iDIR/music.png" "No online music found" "Add some with Manage Music"
    exit 0
  fi

  choice=$(
    awk -F'|' '{print $1}' "$music_list" |
      sort |
      rofi -i -dmenu -config "$rofi_theme" \
        -theme-str 'entry { placeholder: "Choose Online Station"; }'
  )

  [[ -z "$choice" ]] && exit 1

  link=$(awk -F'|' -v name="$choice" '$1 == name {print $2; exit}' "$music_list")

  if [[ -z "$link" ]]; then
    notify-send -u low -i "$iDIR/music.png" "URL not found for" "$choice"
    exit 1
  fi

  music_playing && stop_music
  notification "Now Playing:" "$choice"

  "$TERMINAL" --class cava-visualizer -e cava &
  mpv --no-video --shuffle "$link"
}

# Manage music list
manage_music() {
  sub_choice=$(
    printf "Add Music\nRemove Music\nView List" |
      rofi -dmenu -config "$rofi_theme_menu" \
        -theme-str 'entry { placeholder: "?️ Manage Music List"; }'
  )

  case "$sub_choice" in
    "Add Music")
      name=$(
        rofi -dmenu -lines 0 -config "$rofi_theme_menu" \
          -theme-str 'entry { placeholder: " Enter Music Title"; }'
      )
      [[ -z "$name" ]] && return

      url=$(
        rofi -dmenu -lines 0 -config "$rofi_theme_menu" \
          -theme-str 'entry { placeholder: " Enter Music URL"; }'
      )
      [[ -z "$url" ]] && return

      echo "$name|$url" >> "$music_list"
      notification "Added" "$name"
    ;;
    "Remove Music")
      entry=$(
        awk -F'|' '{print $1}' "$music_list" |
          rofi -dmenu -config "$rofi_theme_menu" \
            -theme-str 'entry { placeholder: "Select Music to Remove"; }'
      )

      [[ -z "$entry" ]] && return

      grep -vF "$entry" "$music_list" > "$music_list.tmp" &&
        mv "$music_list.tmp" "$music_list"

      notification "Removed" "$entry"
    ;;
    "View List")
      awk -F'|' '{print $1}' "$music_list" |
        rofi -dmenu -config "$rofi_theme_menu" \
          -theme-str 'entry { placeholder: "Online Music List"; }' >/dev/null
    ;;
  esac
}

# Main menu
user_choice=$(
  printf "%s\n" \
    "Play from Online Stations" \
    "Play from Music directory" \
    "Shuffle Play from Music directory" \
    "Stop RofiBeats" \
    "Manage Music List" |
      rofi -dmenu -config "$rofi_theme_menu" \
        -theme-str 'entry { placeholder: "Rof!Beats Menu"; }'
)

case "$user_choice" in
  "Play from Online Stations") play_online_music ;;
  "Play from Music directory") play_local_music ;;
  "Shuffle Play from Music directory") shuffle_local_music ;;
  "Stop RofiBeats") music_playing && stop_music ;;
  "Manage Music List") manage_music ;;
esac
