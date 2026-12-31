
----------------------------------------------------------------------
-- USER DEFAULT APPLICATIONS & ENVIRONMENT
----------------------------------------------------------------------

-- Preferred text editor (checks $EDITOR environment variable, falls back to "nano")
local default_editor = os.getenv("EDITOR") or "nano"
hl.env("EDITOR", default_editor)

-- Custom Lua variable accessible inside your Hyprland configuration
local edit = default_editor

----------------------------------------------------------------------
-- DEFAULT APPLICATIONS (For UserKeybinds.lua & Waybar Modules)
----------------------------------------------------------------------
-- Terminal
local term = "kitty"

-- File Manager
local files = "thunar"

----------------------------------------------------------------------
-- ROFI & SEARCH ENGINE SETTINGS
----------------------------------------------------------------------
-- Default Search Engine for ROFI Search (SUPER + S script)
local search_engine = "https://www.google.com/search?q={}"

----------------------------------------------------------------------
-- EXPORT GLOBALS (Allows other Lua files like keybinds.lua to access them)
----------------------------------------------------------------------
return {
    edit = edit,
    term = term,
    files = files,
    search_engine = search_engine,
}
