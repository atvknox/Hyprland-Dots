hl.config({
    general = {
        border_size = 2,
        gaps_in = 7,
        gaps_out = 7,
        ["col.active_border"] = "rgba(FFFFFFFF)",
        ["col.inactive_border"] = "rgba(FFFFFF55)",
    },

    decoration = {
        rounding = 6,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1.0,
        dim_inactive = false,

        shadow = {
            enabled = false,
        },

        blur = {
            enabled = false,
        },
    },

    group = {
        ["col.border_active"] = "rgba(FFFFFFFF)",

        groupbar = {
            ["col.active"] = "rgba(000000FF)",
        },
    },

    animations = {
        enabled = true,

        bezier = {
            "windowOpen, 0.16, 1.2, 0.3, 1",
            "windowClose, 0.7, 0, 0.84, 2",
            "overshot, 0.05, 0.9, 0.1, 1.1",
            "bounce, 0.34, 1.56, 0.64, 1",
            "elastic, 0.5, 1.5, 0.5, 1",
            "smoothOut, 0.16, 1, 0.3, 1",
            "smoothIn, 0.7, 0, 0.84, 0",
        },

        animation = {
            "windows, 1, 11, windowOpen, popin 75%",
            "windowsOut, 1, 14, windowClose, popin 75%",
            "windowsMove, 1, 8, elastic",
            "border, 1, 10, bounce",
            "fade, 1, 9, smoothOut",
            "workspaces, 1, 9, elastic, slide",
            "specialWorkspace, 1, 9, bounce, slidevert",
            "layers, 1, 9, windowOpen, popin 85%",
        },
    },
})
