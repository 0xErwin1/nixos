hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "16")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "16")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("NIXOS_OZONE_WL", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("GDK_SCALE", "1")
hl.env("GDK_DPI_SCALE", "0.8")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- Permission changes only apply after a Hyprland restart.
hl.permission({ binary = "/usr/(bin|local/bin)/grim", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/usr/(bin|local/bin)/hyprpm", type = "plugin", mode = "allow" })

hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "0x1080", scale = 1 })

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 16")
    hl.exec_cmd([[tmux setenv -g HYPRLAND_INSTANCE_SIGNATURE "$HYPRLAND_INSTANCE_SIGNATURE"]])
    hl.exec_cmd("nm-applet &")
    hl.exec_cmd("blueman-adapters &")
    hl.exec_cmd("udiskie -t &")
    hl.exec_cmd("solaar -b regular -w hide &")
    hl.exec_cmd("hyprpaper")
end)

hl.config({
    ecosystem = {
        enforce_permissions = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    general = {
        gaps_in = 0,
        gaps_out = 5,
        border_size = 1,
        resize_on_border = true,
        -- Scrolling: windows sit on an infinitely growing horizontal tape instead
        -- of partitioning the workspace, which is what made a second window split
        -- the focused one. Paired with a full-width column below, every window
        -- keeps the whole viewport and moving focus scrolls the tape.
        layout = "scrolling",
        allow_tearing = true,
    },

    -- A column is one window and measures the full viewport, so nothing ever
    -- opens reduced. `explicit_column_widths` is the set `layoutmsg colresize
    -- +conf/-conf` cycles through, and it has to be pinned to 1.0 or a resize
    -- bind reintroduces narrow columns.
    scrolling = {
        column_width = 1.0,
        explicit_column_widths = "1.0",
    },

    animations = {
        enabled = true,
    },

    decoration = {
        rounding = 10,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
        },

        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 1,
        disable_hyprland_logo = false,
        disable_splash_rendering = true,
    },

    -- Hybrid Intel (primary) + NVIDIA setup: the external monitor is driven by
    -- the NVIDIA GPU. Hardware cursors stutter there because the cursor buffer
    -- is re-imported into the secondary GPU's KMS on every move. Software
    -- cursors are composited by Hyprland and stay smooth on that output.
    cursor = {
        no_hardware_cursors = true,
    },

    -- Fullscreen video makes Hyprland push the window's content type and an
    -- auto-HDR switch to the connector. Both force a modeset: eDP-1 blanks and
    -- the NVIDIA-driven DP-1 loops on EINVAL with artifacts. Neither monitor
    -- benefits from them.
    render = {
        send_content_type = false,
        cm_auto_hdr = 0,
    },

    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "ctrl:nocaps",
        kb_rules = "",

        follow_mouse = 1,
        sensitivity = 0,
        accel_profile = "flat",

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.curve("snappy", { type = "bezier", points = { { 0.4, 0.02 }, { 0.6, 0.95 } } })

hl.animation({ leaf = "global", enabled = true, speed = 0.7, bezier = "snappy" })
hl.animation({ leaf = "windows", enabled = true, speed = 0.7, bezier = "snappy" })
hl.animation({ leaf = "fade", enabled = true, speed = 0.7, bezier = "snappy" })
hl.animation({ leaf = "workspaces", enabled = false })

hl.device({ name = "tpps/2-elan-trackpoint", sensitivity = -0.5 })
