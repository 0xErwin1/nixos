local mod = "SUPER"

local terminal = "kitty"
local fileManager = "pcmanfm"
local browser = "brave-origin-nightly"
local workBrowser = "firefox"
local screenshot = [[hyprshot -m region --raw | satty --filename - --output-filename $HOME/Pictures/Screenshots/screenshot-$(date +'%Y-%m-%d_%H-%M-%S').png --early-exit --actions-on-enter save-to-clipboard --save-after-copy --copy-command wl-copy]]

local function key(mods, k)
    if mods == "" then
        return k
    end

    return mods .. " + " .. k
end

-- Session and window state
hl.bind(key(mod .. " + SHIFT", "Q"), hl.dsp.exit())
hl.bind(key(mod, "W"), hl.dsp.window.close())
hl.bind(key(mod, "V"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(key(mod, "F"), hl.dsp.window.float({ action = "toggle" }))
-- Pseudo-tiling is a dwindle concept and does nothing under the scrolling layout.
hl.bind(key(mod, "Space"), hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Workspaces 1-10 on the focused monitor; key 0 maps to workspace 10.
for i = 1, 10 do
    local k = tostring(i % 10)

    hl.bind(key(mod, k), hl.dsp.focus({ workspace = i, on_current_monitor = true }))
    hl.bind(key(mod .. " + SHIFT", k), hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(key(mod, "S"), hl.dsp.workspace.toggle_special("magic"))
hl.bind(key(mod .. " + SHIFT", "S"), hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(key(mod, "mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key(mod, "mouse_up"), hl.dsp.focus({ workspace = "e-1" }))

-- Focus with HJKL. Horizontal focus goes through the scrolling layout: the
-- generic directional focus searches by on-screen geometry, so it can miss a
-- full-width column that sits off-screen on the tape. The layout's own focus
-- walks columns in order and scrolls the tape to the target.
hl.bind(key(mod, "H"), hl.dsp.layout("focus l"))
hl.bind(key(mod, "L"), hl.dsp.layout("focus r"))
hl.bind(key(mod, "K"), hl.dsp.focus({ direction = "up" }))
hl.bind(key(mod, "J"), hl.dsp.focus({ direction = "down" }))

-- Scrolling layout: moving a window sideways into a neighbor stacks both in
-- one column. Swap whole columns instead so every window keeps its own.
hl.bind(key(mod .. " + SHIFT", "H"), hl.dsp.layout("swapcol l"))
hl.bind(key(mod .. " + SHIFT", "L"), hl.dsp.layout("swapcol r"))
-- Explicit stacking: join the previous column, or split back out of a stack.
hl.bind(key(mod .. " + SHIFT", "K"), hl.dsp.layout("consume"))
hl.bind(key(mod .. " + SHIFT", "J"), hl.dsp.layout("promote"))

-- Column widths: toggle the focused column between half and full width, or
-- set every column on the workspace to side-by-side halves / full width.
hl.bind(key(mod, "R"), hl.dsp.layout("colresize +conf"))
hl.bind(key(mod .. " + SHIFT", "R"), hl.dsp.layout("colresize all 0.5"))
hl.bind(key(mod .. " + CTRL", "R"), hl.dsp.layout("colresize all 1.0"))

hl.bind(key("ALT + SHIFT", "H"), hl.dsp.window.resize({ x = -20, y = 0, relative = true }))
hl.bind(key("ALT + SHIFT", "L"), hl.dsp.window.resize({ x = 20, y = 0, relative = true }))
hl.bind(key("ALT + SHIFT", "J"), hl.dsp.window.resize({ x = 0, y = 20, relative = true }))
hl.bind(key("ALT + SHIFT", "K"), hl.dsp.window.resize({ x = 0, y = -20, relative = true }))

-- Stack cycling walks every window, including ones on other workspaces. It
-- lives on Tab because SUPER+HJKL is directional focus.
hl.bind(key(mod, "Tab"), hl.dsp.window.cycle_next())
hl.bind(key(mod .. " + SHIFT", "Tab"), hl.dsp.window.cycle_next({ next = false }))

hl.bind(key(mod, "X"), hl.dsp.focus({ monitor = "+1" }))
hl.bind(key(mod .. " + SHIFT", "X"), hl.dsp.focus({ monitor = "-1" }))

hl.bind(key(mod, "mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(key(mod, "mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Menus
hl.bind(key(mod, "M"), hl.dsp.exec_cmd("app-launcher"))
hl.bind(key(mod .. " + SHIFT", "M"), hl.dsp.exec_cmd("window-switcher"))

-- Applications
hl.bind(key(mod, "Return"), hl.dsp.exec_cmd(terminal))
hl.bind(key(mod, "E"), hl.dsp.exec_cmd(fileManager))
hl.bind(key(mod, "B"), hl.dsp.exec_cmd(browser))
hl.bind(key(mod .. " + SHIFT", "B"), hl.dsp.exec_cmd(workBrowser))
hl.bind(key(mod, "P"), hl.dsp.exec_cmd(screenshot))
hl.bind(key(mod .. " + CTRL", "L"), hl.dsp.exec_cmd("hyprlock"))
hl.bind(key(mod .. " + ALT", "B"), hl.dsp.exec_cmd("bt-menu"))
hl.bind(key(mod, "D"), hl.dsp.exec_cmd("voxtype record toggle"))

-- Volume, brightness and notifications: repeat while held, work when locked.
local repeatLocked = { locked = true, repeating = true }

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), repeatLocked)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), repeatLocked)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), repeatLocked)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), repeatLocked)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), repeatLocked)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), repeatLocked)
hl.bind("XF86NotificationCenter", hl.dsp.exec_cmd("dunstctl set-paused toggle"), repeatLocked)

-- Media controls work on the lockscreen.
local locked = { locked = true }

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), locked)
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), locked)
