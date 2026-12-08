-- Hyprland 0.56.2, Lua config. Based on /usr/share/hypr/hyprland.lua
-- IMPORTANT: 0.56 has NO hl.exec_once — only hl.exec_cmd (inside hl.on("hyprland.start")).

-- Load modules from this config's folder explicitly,
-- so nothing else on package.path can shadow them.
local dir = os.getenv("HOME") .. "/.config/hypr"
package.path = dir .. "/?.lua;" .. package.path

require("monitors")  -- monitor layout, edit this one for your screens
require("input")     -- keyboard, mouse, touchpad
require("look")      -- borders, blur, animations, theme colors
require("rules")     -- window rules
require("binds")     -- all keybinds
require("autostart") -- system autostart + us layout in kitty

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
-- Shared variables (cursor, PATH, AQ_DRM_DEVICES) live in ~/.config/uwsm/env*
-- NVIDIA only: hardware video decode and GLX through the nvidia driver.
-- Checked at startup so the same config works on AMD/Intel boxes.
if io.open("/proc/driver/nvidia/version", "r") then
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NVD_BACKEND", "direct")
end

-- Wayland by default, X11 as a fallback
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland,x11")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        -- false: apps (Telegram etc.) can NOT pull you to their window on their own
        focus_on_activate = false,
    },
    ecosystem = {
        no_update_news = true,
    },
})
