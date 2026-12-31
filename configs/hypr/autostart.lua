---------------------------------------------------------------------
--Cursors
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "22")
---------------------------------------------------------------------

----------------------------------------------------------------------
-- PATHS & VARIABLES
----------------------------------------------------------------------
local home = os.getenv("HOME")
local scriptsDir = home .. "/.config/hypr/scripts"
local userScripts = home .. "/.config/hypr/UserScripts"

local wallDIR = home .. "/Pictures/wallpapers"
local lock = scriptsDir .. "/LockScreen.sh"
local SwwwRandom = userScripts .. "/WallpaperAutoChange.sh"
local livewallpaper = ""

----------------------------------------------------------------------
-- AUTOSTART (ON HYPRLAND LAUNCH ONLY)
----------------------------------------------------------------------
hl.on("hyprland.start", function()
    -- Wallpaper Daemon
    hl.exec_cmd("awww-daemon")

    -- System & Desktop Environment Init
--    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
--    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd(scriptsDir .. "/KeybindsLayoutInit.sh")

    -- Terminal Drop-down
    hl.exec_cmd(scriptsDir .. "/Dropterminal.sh kitty &")

    -- Polkit Authentication Agent
    hl.exec_cmd(scriptsDir .. "/Polkit.sh")

    -- System Tray & Daemons
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("dunst")

    -- Bar & Overview (Only launches once on login)
    hl.exec_cmd("waybar")
    hl.exec_cmd("qs")

    -- Utilities & Services
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Idle & Sunset
    hl.exec_cmd("hypridle")
    hl.exec_cmd(scriptsDir .. "/Hyprsunset.sh init")

    -- Keyring / Secrets
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")

    -- Custom Scripts
    hl.exec_cmd(home .. "/.local/bin/shubha.sh")

    --Cursors 
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")

    --Greyscale mode
    hl.exec_cmd("hyprshade on grayscale")
end)
