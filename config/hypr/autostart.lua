-- Autostart: system stuff only.
-- IMPORTANT: Hyprland 0.56 has NO hl.exec_once — only hl.exec_cmd.
-- An error inside hl.on(...) is not caught by --verify-config and silently aborts
-- the whole block, so keep only plain exec_cmd calls here.
--
-- Not started here (they come up on their own):
--   swaync — via D-Bus on the first notification
--   waybar — via the win+Shift+Space bind

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")

    -- Password prompt agent (GUI sudo, mounting, etc.)
    hl.exec_cmd("uwsm-app -- /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- Clipboard history (stored in ~/.cache/cliphist, survives reboot)
    hl.exec_cmd("uwsm-app -- wl-paste --type text --watch cliphist store")
    hl.exec_cmd("uwsm-app -- wl-paste --type image --watch cliphist store")

    -- Auto-lock and volume OSD
    hl.exec_cmd("uwsm-app -- hypridle -c " .. os.getenv("HOME") .. "/.config/hypr/hypridle.conf")
    hl.exec_cmd("uwsm-app -- swayosd-server")

    -- Wallpaper: daemon + restore the last chosen one (scripts/wallpaper waits for the daemon)
    hl.exec_cmd("uwsm-app -- awww-daemon --format xrgb")
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/wallpaper restore")
end)

---------------------------------
---- US LAYOUT IN KITTY ----
---------------------------------
-- Every time focus moves to kitty, switch to the first layout (us).
-- Replaces the old term-layout.sh script (socat + socket2).
hl.on("window.active", function()
    local w = hl.get_active_window()
    if w and w.class == "kitty" then
        hl.exec_cmd("hyprctl switchxkblayout all 0")
    end
end)
