
----------------------------------------------------------------------
-- HYPRLAND USER SETTINGS
----------------------------------------------------------------------

hl.config({
    -- Dwindle Layout Options
    dwindle = {
        -- pseudotile = true,
        preserve_split = true,
        -- smart_split = true,
    },

    -- Master Layout Options
    master = {
        new_status = "master",
        new_on_top = 1,
        mfact = 0.5,
    },

    -- General Window Manager Options
    general = {
        resize_on_border = true,
        layout = "dwindle",
    },

    -- Input Device Configuration
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        repeat_rate= 20,
        repeat_delay = 550,

        sensitivity = 0, -- Mouse sensitivity
        -- accel_profile = "", -- flat or adaptive or empty for libinput default
        numlock_by_default = true,
        left_handed = false,
        follow_mouse = 1,
        float_switch_override_focus = false,

        -- Touchpad Settings
        touchpad = {
            disable_while_typing = true,
            natural_scroll = true,
            clickfinger_behavior = true,
            middle_button_emulation = false,
            tap_to_click = true,
            drag_lock = false,
        },

        -- Touchscreen Settings
        touchdevice = {
            enabled = true,
        },

        -- Tablet Settings
        tablet = {
            transform = 0,
            left_handed = 0,
        },
    },

    -- Gesture Configurations (Includes 3-finger zoom & workspace swipes)
    gestures = {
        gesture = {
            "3, horizontal, workspace",
            "3, up, dispatcher, exec, hyprctl keyword cursor:zoom_factor \"$(hyprctl getoption cursor:zoom_factor | awk 'NR==1 {factor = $2; if (factor < 1) {factor = 1}; print factor * 1.5}')\"",
            "3, down, dispatcher, exec, hyprctl keyword cursor:zoom_factor \"$(hyprctl getoption cursor:zoom_factor | awk 'NR==1 {factor = $2; if (factor < 1) {factor = 1}; print factor / 1.5}')\"",
        },
        workspace_swipe_distance = 500,
        workspace_swipe_invert = true,
        workspace_swipe_min_speed_to_force = 30,
        workspace_swipe_cancel_ratio = 0.5,
        workspace_swipe_create_new = true,
        workspace_swipe_forever = true,
        -- workspace_swipe_use_r = true,
    },

    -- Miscellaneous Settings
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        -- vfr = true,
        -- vrr = 2,
        mouse_move_enables_dpms = true,
        enable_swallow = false,
        swallow_regex = "^(kitty)$",
        focus_on_activate = false,
        initial_workspace_tracking = 0,
        middle_click_paste = false,
        enable_anr_dialog = true, -- Application Not Responding dialog
        anr_missed_pings = 15,    -- ANR threshold
        allow_session_lock_restore = true, -- Prevents lockscreen crash on resume
    },

    -- OpenGL Settings (Uncomment if needed)
    -- opengl = {
    --     nvidia_anti_flicker = true,
    -- },

    -- Keybind & Focus Binds Behavior
    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles = true,
        pass_mouse_when_bound = false,
    },

    -- XWayland Scaling Configuration
    xwayland = {
        enabled = true,
        force_zero_scaling = true,
    },

    -- Rendering Options
    render = {
        direct_scanout = 0,
    },

    -- Cursor Customization & Behavior
    cursor = {
        sync_gsettings_theme = true,
        no_hardware_cursors = 2, -- Change to 1 to disable hardware cursors
        enable_hyprcursor = true,
        warp_on_change_workspace = 2,
        no_warps = true,
    },
})
