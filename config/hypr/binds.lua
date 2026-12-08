-- Keybinds. win = SUPER
-- `uwsm-app --` launches an app in its own systemd scope (the right way under uwsm)
local mod     = "SUPER"
local scripts = "~/.config/hypr/scripts/"
local app     = function(cmd) return hl.dsp.exec_cmd("uwsm-app -- " .. cmd) end

-- Open a window with the given title, or close it if it's already open.
local function toggle_window(title, cmd)
    return function()
        local wins = hl.get_windows({ title = title })
        if #wins > 0 then
            hl.dispatch(hl.dsp.window.close({ window = "address:" .. wins[1].address }))
        else
            hl.exec_cmd("uwsm-app -- " .. cmd)
        end
    end
end

-- Toggle floating. When a window becomes floating it gets
-- 1/2 monitor width x 1/2 monitor height (1/4 of the area) and is centered.
local function toggle_float()
    local w = hl.get_active_window()
    if not w then return end
    local a = "address:" .. w.address
    local was_floating = w.floating -- remember BEFORE toggling
    hl.dispatch(hl.dsp.window.float({ action = "toggle", window = a }))
    if not was_floating then -- was tiled -> now floating
        local m = w.monitor or hl.get_active_monitor()
        hl.dispatch(hl.dsp.window.resize({
            x = math.floor(m.width / m.scale / 2),
            y = math.floor(m.height / m.scale / 2),
            window = a,
        }))
        hl.dispatch(hl.dsp.window.center({ window = a }))
    end
end

-- Minimize the active window: silently move it to the hidden workspace special:minimized
local function minimize()
    local w = hl.get_active_window()
    if w then
        hl.dispatch(hl.dsp.window.move({
            workspace = "special:minimized", follow = false,
            window = "address:" .. w.address,
        }))
    end
end

-- For single-instance apps (Discord, Telegram, Steam):
-- window exists -> show it (if minimized, bring it to the current workspace),
-- no window -> launch the app. classes: possible window classes (exact match).
local function focus_or_launch(classes, cmd)
    return function()
        for _, class in ipairs(classes) do
            local w = hl.get_windows({ class = class })[1]
            if w then
                local a = "address:" .. w.address
                if w.workspace and w.workspace.name == "special:minimized" then
                    local cur = hl.get_active_workspace()
                    hl.dispatch(hl.dsp.window.move({ workspace = tostring(cur.id), window = a }))
                end
                hl.dispatch(hl.dsp.focus({ window = a }))
                return
            end
        end
        hl.exec_cmd("uwsm-app -- " .. cmd)
    end
end

--------------
---- APPS ----
--------------
hl.bind(mod .. " + Return", hl.dsp.exec_cmd("uwsm-app -- kitty --directory=\"$(" .. scripts .. "cwd-terminal)\""), { description = "Terminal (in the current folder)" })
-- Steam: bypass the VPN via mullvad-exclude only if the Mullvad daemon is running
-- (mullvad-exclude fails without it; the daemon no longer starts at boot)
local steam_cmd = [[sh -c 'if systemctl is-active -q mullvad-daemon; then exec mullvad-exclude steam; else exec steam; fi']]
hl.bind(mod .. " + S", focus_or_launch({ "steam" }, steam_cmd),                                       { description = "Steam (bypasses the VPN if Mullvad is running)" })
hl.bind(mod .. " + D", focus_or_launch({ "vesktop" }, "vesktop"),                                     { description = "Vesktop" })
hl.bind(mod .. " + A", focus_or_launch({ "org.telegram.desktop", "TelegramDesktop" }, "Telegram"),     { description = "Telegram" })
hl.bind(mod .. " + W", app("firefox"),  { description = "Firefox (new window every time)" })
hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd("pkill rofi || rofi -show drun"), { description = "App launcher" })
hl.bind(mod .. " + V", hl.dsp.exec_cmd("cliphist list | rofi -dmenu | cliphist decode | wl-copy"), { description = "Clipboard history" })

----------------------
---- SYSTEM / MENUS ----
----------------------
hl.bind(mod .. " + SHIFT + SPACE", hl.dsp.exec_cmd(scripts .. "toggle-waybar"), { description = "Toggle waybar" })
hl.bind(mod .. " + SHIFT + N", toggle_window("wlctl", "kitty --title wlctl -e wlctl"),         { description = "Wi-Fi menu" })
hl.bind(mod .. " + SHIFT + B", toggle_window("bluetooth", "kitty --title bluetooth -e bluetui"), { description = "Bluetooth menu" })
hl.bind(mod .. " + ESCAPE",        hl.dsp.exec_cmd(scripts .. "powermenu"),   { description = "Power menu" })
hl.bind(mod .. " + CTRL + I",      hl.dsp.exec_cmd(scripts .. "toggle-idle"), { description = "Toggle auto-lock" })
hl.bind(mod .. " + SHIFT + S",     hl.dsp.exec_cmd(scripts .. "screenshot"),  { description = "Region screenshot: to folder and clipboard" })
-- Fallback session exit (in case rofi/the power menu doesn't work)
hl.bind(mod .. " + SHIFT + ESCAPE", hl.dsp.exec_cmd("uwsm stop"), { description = "Log out" })

---------------------------
---- THEMES & WALLPAPERS ----
---------------------------
-- scripts/theme: Symphony engine + remember the theme's wallpaper (survives reboot)
hl.bind(mod .. " + CTRL + SHIFT + SPACE", hl.dsp.exec_cmd(scripts .. "theme switch"), { description = "Switch theme" })
hl.bind(mod .. " + ALT + I", hl.dsp.exec_cmd("kitty --title symphony-browse -e " .. scripts .. "theme browse"), { description = "Theme browser" })
hl.bind(mod .. " + ALT + SPACE", hl.dsp.exec_cmd(scripts .. "wallPicker"), { description = "Wallpaper picker" })

-----------------------
---- WINDOW MODES ----
-----------------------
hl.bind(mod .. " + Q",       hl.dsp.window.close(), { description = "Close window" })
hl.bind(mod .. " + ALT + K", hl.dsp.window.kill(),  { description = "Force-kill window" })
hl.bind(mod .. " + T", toggle_float,                                                               { description = "Toggle floating (1/4 of the screen)" })
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),       { description = "Fullscreen" })
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }),       { description = "Maximize (keeps borders and bar)" })
hl.bind(mod .. " + Z", minimize,                                         { description = "Minimize window" })
hl.bind(mod .. " + SHIFT + Z", hl.dsp.exec_cmd(scripts .. "restore-minimized"), { description = "Restore minimized" })
hl.bind(mod .. " + G", hl.dsp.layout("togglesplit"),                     { description = "Toggle split direction" })

--------------------------------
---- WINDOWS: KEYBOARD CONTROL ----
--------------------------------
-- dir: direction; keys: the arrow and the vim key for it
local dirs = {
    { dir = "left",  arrow = "left",  vim = "H", dx = -40, dy = 0   },
    { dir = "right", arrow = "right", vim = "L", dx = 40,  dy = 0   },
    { dir = "up",    arrow = "up",    vim = "K", dx = 0,   dy = -40 },
    { dir = "down",  arrow = "down",  vim = "J", dx = 0,   dy = 40  },
}
for _, d in ipairs(dirs) do
    for _, key in ipairs({ d.arrow, d.vim }) do
        -- win + key: move focus
        hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = d.dir }))
        -- win + Shift + key: move the window
        hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = d.dir }))
        -- win + Ctrl + key: resize (can be held)
        hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.resize({ x = d.dx, y = d.dy, relative = true }), { repeating = true })
    end
end

-- Move the window to another monitor
hl.bind(mod .. " + bracketleft",  hl.dsp.window.move({ monitor = "+1" }), { description = "Window to next monitor" })
hl.bind(mod .. " + bracketright", hl.dsp.window.move({ monitor = "-1" }), { description = "Window to previous monitor" })

--------------------
---- WORKSPACES ----
--------------------
-- win+digit — go to workspace, win+Shift+digit — move the window there.
-- code:10..19 are the physical keys 1..0, so they also work on the Russian layout.
for i = 1, 10 do
    local key = "code:" .. (i + 9)
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

---------------
---- MOUSE ----
---------------
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true }) -- win+LMB: move
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- win+RMB: resize
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

--------------------
---- MEDIA KEYS ----
--------------------
-- Volume and brightness with an OSD (swayosd) on the active monitor
local function osd(args)
    return function()
        local m = hl.get_active_monitor()
        hl.exec_cmd("swayosd-client --monitor " .. m.name .. " " .. args)
    end
end
local media = { repeating = true, locked = true }
hl.bind("XF86AudioRaiseVolume",  osd("--output-volume raise"),       media)
hl.bind("XF86AudioLowerVolume",  osd("--output-volume lower"),       media)
hl.bind("XF86AudioMute",         osd("--output-volume mute-toggle"), media)
hl.bind("XF86AudioMicMute",      osd("--input-volume mute-toggle"),  media)
hl.bind("XF86MonBrightnessUp",   osd("--brightness raise"),          media)
hl.bind("XF86MonBrightnessDown", osd("--brightness lower"),          media)
-- Player: playerctl controls any player (Spotify, browser, Telegram...)
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
