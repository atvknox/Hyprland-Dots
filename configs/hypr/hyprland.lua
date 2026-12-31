
----------------------------------------------------------------------
-- 1. INITIAL BOOT SCRIPT
----------------------------------------------------------------------
hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/initial-boot.sh")

----------------------------------------------------------------------
-- 2. CORE LUA MODULES
----------------------------------------------------------------------
_G.defaults = require("defaults")

require("env")
require("settings")
require("decorations")
require("windowrules")
require("autostart")
require("keybinds")

----------------------------------------------------------------------

----------------------------------------------------------------------
-- 4. INLINE SPECIAL RULES & BINDS
----------------------------------------------------------------------

-- Special Window Rule: qiq (Rofi-successor)
hl.window_rule({
    name = "rof!-successor",
    match = { class = "^(qiq)$" },
    float = true,
    pin = true,
    stay_focused = true,

    -- smaller window
    size = "500 120",

    -- bottom-left
    move = "30 650",

    rounding = 0,
    no_blur = true,
    no_shadow = true,
    border_size = 0,
    force_rgbx = true,
    no_anim = true,
})

-- qiq Keybinding
--hl.bind("SUPER_ALT", "Q", "exec", "pkill qiq || QT_QPA_PLATFORM=xcb qiq")
--hl.bind("SUPER_ALT", "Q", "exec", "pkill qiq || QT_QPA_PLATFORM=xcb qiq")
--hl.bind("SUPER + ALT + Q", "exec", "pkill qiq || QT_QPA_PLATFORM=xcb qiq")

-- Special Layer Rule: logout-instant
hl.layer_rule({
    name = "logout-instant",
    match = { namespace = "^(logout_dialog)$" },
    no_anim = true,
})




-- HyprMod managed settings
require("hyprland-gui")
