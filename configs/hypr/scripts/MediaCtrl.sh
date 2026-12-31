#!/usr/bin/env bash

music_icon="$HOME/.config/swaync/icons/music.png"

get_mpv_player() {
    playerctl -l | grep '^mpv\.' | head -n1
}

mpv_player() {
    local player
    player=$(get_mpv_player)

    if [[ -z "$player" ]]; then
        echo "MPV MPRIS player not found" >&2
        return 1
    fi

    printf '%s\n' "$player"
}

play_next() {
    playerctl -p "$(mpv_player)" next
    show_music_notification
}

play_previous() {
    playerctl -p "$(mpv_player)" previous
    show_music_notification
}

toggle_play_pause() {
    playerctl -p "$(mpv_player)" play-pause
    sleep 0.1
    show_music_notification
}

stop_playback() {
    playerctl -p "$(mpv_player)" stop
    notify-send -e -u low -i "$music_icon" "Playback:" "Stopped"
}

show_music_notification() {
    local player
    player=$(mpv_player) || return

    local status
    status=$(playerctl -p "$player" status 2>/dev/null) || return

    if [[ "$status" == "Playing" ]]; then
        local song_title song_artist
        song_title=$(playerctl -p "$player" metadata title)
        song_artist=$(playerctl -p "$player" metadata artist)

        notify-send -e -u low -i "$music_icon" \
            "Now Playing:" "$song_title by $song_artist"

    elif [[ "$status" == "Paused" ]]; then
        notify-send -e -u low -i "$music_icon" \
            "Playback:" "Paused"
    fi
}

case "$1" in
    "--nxt")
        play_next
        ;;
    "--prv")
        play_previous
        ;;
    "--pause")
        toggle_play_pause
        ;;
    "--stop")
        stop_playback
        ;;
    *)
        echo "Usage: $0 [--nxt|--prv|--pause|--stop]"
        exit 1
        ;;
esac
