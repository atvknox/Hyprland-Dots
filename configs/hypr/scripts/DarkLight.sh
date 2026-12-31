#!/usr/bin/env bash
# Dark and Light Mode Switcher for Hyprland

# 1. Exact Wallpaper Paths
dark_wallpaper="$HOME/Pictures/wallpapers/Wallpaper-Dark.png"
light_wallpaper="$HOME/Pictures/wallpapers/Wallpaper-Light.png"

# Config Paths
kitty_conf="$HOME/.config/kitty/kitty.conf"
wallust_config="$HOME/.config/wallust/wallust.toml"
wallust_rofi="$HOME/.config/wallust/templates/colors-rofi.rasi"
ags_style="$HOME/.config/ags/user/style.css"
dunst_config="$HOME/.config/dunst/dunstrc"
decorations_lua="$HOME/.config/hypr/decorations.lua"
SCRIPTSDIR="$HOME/.config/hypr/scripts"
notif="$HOME/.config/dunst/images/bell.png"

pallete_dark="dark16"
pallete_light="light16"

# 2. Ensure AWWW daemon is running (Replacing SWWW)
awww query || awww-daemon --format xrgb &
sleep 0.2

awww_cmd="awww img"
effect="--transition-bezier .43,1.19,1,.4 --transition-fps 60 --transition-type grow --transition-pos 0.925,0.977 --transition-duration 2"

# 3. Determine Mode & Assign Exact Waybar CSS
theme_cache="$HOME/.cache/.theme_mode"
if [ ! -f "$theme_cache" ]; then
    echo "Light" > "$theme_cache"
fi

if [ "$(cat "$theme_cache")" = "Light" ]; then
    next_mode="Dark"
    next_wallpaper="$dark_wallpaper"
    waybar_target="[Black & White] Brutalist3.css"
else
    next_mode="Light"
    next_wallpaper="$light_wallpaper"
    waybar_target="[White & Black] Brutalist3.css"
fi

update_theme_mode() {
    echo "$next_mode" > "$theme_cache"
}

# 4. Set Hyprland Borders
if [ -f "$decorations_lua" ]; then
    if [ "$next_mode" = "Dark" ]; then
        sed -i 's/\["col\.active_border"\] = .*/\["col.active_border"\] = "rgba(FFFFFFFF)",/' "$decorations_lua"
        sed -i 's/\["col\.inactive_border"\] = .*/\["col.inactive_border"\] = "rgba(FFFFFF55)",/' "$decorations_lua"
        
        hyprctl keyword general:col.active_border "rgba(FFFFFFFF)" >/dev/null 2>&1
        hyprctl keyword general:col.inactive_border "rgba(FFFFFF55)" >/dev/null 2>&1
    else
        sed -i 's/\["col\.active_border"\] = .*/\["col.active_border"\] = "rgba(000000FF)",/' "$decorations_lua"
        sed -i 's/\["col\.inactive_border"\] = .*/\["col.inactive_border"\] = "rgba(00000055)",/' "$decorations_lua"
        
        hyprctl keyword general:col.active_border "rgba(000000FF)" >/dev/null 2>&1
        hyprctl keyword general:col.inactive_border "rgba(00000055)" >/dev/null 2>&1
    fi
fi

# 5. Set Waybar Style
set_waybar_style() {
    waybar_styles="$HOME/.config/waybar/style"
    waybar_style_link="$HOME/.config/waybar/style.css"
    style_file="$waybar_styles/$waybar_target"

    if [ -f "$style_file" ]; then
        ln -sf "$style_file" "$waybar_style_link"
    else
        echo "Waybar style file not found: $style_file"
    fi
}

set_waybar_style

# 6. Wallust Config Updates
if [ -f "$wallust_config" ]; then
    if [ "$next_mode" = "Dark" ]; then
        sed -i 's/^palette = .*/palette = "'"$pallete_dark"'"/' "$wallust_config"
    else
        sed -i 's/^palette = .*/palette = "'"$pallete_light"'"/' "$wallust_config"
    fi
fi

# 7. AGS Styling Updates
if command -v ags >/dev/null 2>&1 && [ -f "$ags_style" ]; then    
    if [ "$next_mode" = "Dark" ]; then
        sed -i '/@define-color noti-bg/s/rgba([0-9]*,\s*[0-9]*,\s*[0-9]*,\s*[0-9.]*);/rgba(0, 0, 0, 0.4);/' "${ags_style}"
        sed -i '/@define-color text-color/s/rgba([0-9]*,\s*[0-9]*,\s*[0-9]*,\s*[0-9.]*);/rgba(255, 255, 255, 0.7);/' "${ags_style}" 
        sed -i '/@define-color noti-bg-alt/s/#.*;/#111111;/' "${ags_style}"
    else
        sed -i '/@define-color noti-bg/s/rgba([0-9]*,\s*[0-9]*,\s*[0-9]*,\s*[0-9.]*);/rgba(255, 255, 255, 0.4);/' "${ags_style}"
        sed -i '/@define-color text-color/s/rgba([0-9]*,\s*[0-9]*,\s*[0-9]*,\s*[0-9.]*);/rgba(0, 0, 0, 0.7);/' "${ags_style}"
        sed -i '/@define-color noti-bg-alt/s/#.*;/#F0F0F0;/' "${ags_style}"
    fi
fi

# 8. Kitty Colors
if [ -f "$kitty_conf" ]; then
    if [ "$next_mode" = "Dark" ]; then
        sed -i '/^foreground /s/^foreground .*/foreground #dddddd/' "${kitty_conf}"
        sed -i '/^background /s/^background .*/background #000000/' "${kitty_conf}"
        sed -i '/^cursor /s/^cursor .*/cursor #dddddd/' "${kitty_conf}"
    else
        sed -i '/^foreground /s/^foreground .*/foreground #000000/' "${kitty_conf}"
        sed -i '/^background /s/^background .*/background #dddddd/' "${kitty_conf}"
        sed -i '/^cursor /s/^cursor .*/cursor #000000/' "${kitty_conf}"
    fi

    for pid_kitty in $(pidof kitty); do
        kill -SIGUSR1 "$pid_kitty" 2>/dev/null
    done
fi

# 9. Set Wallpaper with AWWW
$awww_cmd "${next_wallpaper}" $effect

# 10. QT5 / QT6 / Kvantum Settings
if [ "$next_mode" = "Dark" ]; then
    kvantum_theme="catppuccin-mocha-blue"
    qt5ct_color_scheme="$HOME/.config/qt5ct/colors/Catppuccin-Mocha.conf"
    qt6ct_color_scheme="$HOME/.config/qt6ct/colors/Catppuccin-Mocha.conf"
else
    kvantum_theme="catppuccin-latte-blue"
    qt5ct_color_scheme="$HOME/.config/qt5ct/colors/Catppuccin-Latte.conf"
    qt6ct_color_scheme="$HOME/.config/qt6ct/colors/Catppuccin-Latte.conf"
fi

[ -f "$HOME/.config/qt5ct/qt5ct.conf" ] && sed -i "s|^color_scheme_path=.*$|color_scheme_path=$qt5ct_color_scheme|" "$HOME/.config/qt5ct/qt5ct.conf"
[ -f "$HOME/.config/qt6ct/qt6ct.conf" ] && sed -i "s|^color_scheme_path=.*$|color_scheme_path=$qt6ct_color_scheme|" "$HOME/.config/qt6ct/qt6ct.conf"
command -v kvantummanager >/dev/null 2>&1 && kvantummanager --set "$kvantum_theme" 2>/dev/null

# 11. Rofi Colors
if [ -f "$wallust_rofi" ]; then
    if [ "$next_mode" = "Dark" ]; then
        sed -i '/^background:/s/.*/background: rgba(0,0,0,0.7);/' "$wallust_rofi"
    else
        sed -i '/^background:/s/.*/background: rgba(255,255,255,0.9);/' "$wallust_rofi"
    fi
fi

# 12. GTK Theme Switching
set_custom_gtk_theme() {
    mode=$1
    gtk_themes_directory="$HOME/.themes"
    icon_directory="$HOME/.icons"
    
    if [ "$mode" == "Light" ]; then
        search_keywords="*Light*"
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
    else
        search_keywords="*Dark*"
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    fi

    themes=()
    icons=()

    while IFS= read -r -d '' theme_search; do
        themes+=("$(basename "$theme_search")")
    done < <(find "$gtk_themes_directory" -maxdepth 1 -type d -iname "$search_keywords" -print0 2>/dev/null)

    while IFS= read -r -d '' icon_search; do
        icons+=("$(basename "$icon_search")")
    done < <(find "$icon_directory" -maxdepth 1 -type d -iname "$search_keywords" -print0 2>/dev/null)

    if [ ${#themes[@]} -gt 0 ]; then
        selected_theme=${themes[$RANDOM % ${#themes[@]}]}
        gsettings set org.gnome.desktop.interface gtk-theme "$selected_theme"
    fi

    if [ ${#icons[@]} -gt 0 ]; then
        selected_icon=${icons[$RANDOM % ${#icons[@]}]}
        gsettings set org.gnome.desktop.interface icon-theme "$selected_icon"
    fi
}

set_custom_gtk_theme "$next_mode"
update_theme_mode

# 13. Refresh Services
if [ -x "${SCRIPTSDIR}/WallustSwww.sh" ] && command -v wallust >/dev/null 2>&1; then
    "${SCRIPTSDIR}/WallustSwww.sh"
fi

killall waybar rofi dunst ags 2>/dev/null
sleep 0.5

if [ -x "${SCRIPTSDIR}/Refresh.sh" ]; then
    "${SCRIPTSDIR}/Refresh.sh"
else
    waybar &
    dunst &
fi

notify-send -u low "Theme Switched" "Mode set to $next_mode"
exit 0
