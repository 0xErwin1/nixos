-- Class lists are joined into one anchored alternation.
local function classRegex(classes)
    return "^(" .. table.concat(classes, "|") .. ")$"
end

local classFloat = {
    "Lxapperance",
    "nitrogen",
    "wpa_gui",
    "Places",
    "Dialog",
    "pop-up",
    "Thunar",
    "pcmanfm",
    "Piper",
    "Blueman-manager",
    "blueman-manager",
    "Blueman-adapter",
    "blueman-adapter",
    "NordPass",
    "Arandr",
    "Java",
    "TelegramDesktop",
    "whatsapp-nativefier-d40211",
    "whatsdesk",
    "Settings",
    "protonvpn",
    "cpupower-gui",
    "blueman-adapters",
    "SpeedCrunch",
    "swing-App",
    "Gcr-prompter",
    "Steam",
}

local workspaces = {
    {
        name = "workspace-1-personal-browser",
        workspace = "1",
        classes = { "firefox-nightly", "floorp", "LibreWolf", "librewolf", "helium", "brave-origin-nightly" },
    },
    {
        name = "workspace-4-work-browser",
        workspace = "4",
        classes = { "firefoxdeveloperedition", "firefox", "Google-chrome" },
    },
    {
        name = "workspace-7-db",
        workspace = "7",
        classes = { "DBeaver" },
    },
    {
        name = "workspace-8-communication",
        workspace = "8",
        classes = { "TelegramDesktop", "Thunderbird", "zoom", "Zoom Cloud Meetings", "fluent-reader", "discord" },
    },
    {
        name = "workspace-9-multimedia",
        workspace = "9",
        classes = { "Spotify", "Pulseaudio-equalizer-gtk", "Pavucontrol" },
    },
    {
        name = "workspace-10-slack",
        workspace = "10",
        classes = { "Slack" },
    },
}

-- Compositor-level fullscreen for RDR2, equivalent to dispatching
-- fullscreen_state 2 0: Hyprland fills the monitor while the game keeps
-- running in windowed mode.
hl.window_rule({
    name = "rdr2-fullscreen",
    match = { class = "^steam_app_1174180$", title = "^Red Dead Redemption 2$" },
    fullscreen_state = "2 0",
})

hl.window_rule({
    name = "float-dialogs",
    match = { class = classRegex(classFloat) },
    float = true,
})

hl.window_rule({
    name = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Empty XWayland helper windows: keep them out of focus and out of layout.
hl.window_rule({
    name = "no-focus-empty-xwayland",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

for _, rule in ipairs(workspaces) do
    hl.window_rule({
        name = rule.name,
        match = { class = classRegex(rule.classes) },
        workspace = rule.workspace,
    })
end
