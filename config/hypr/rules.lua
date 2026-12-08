-- Window rules
-- https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-----------------
---- GENERAL ----
-----------------
-- Apps can't maximize themselves (you are the one managing windows)
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- XWayland drag fix (same as the default config: float = true).
-- The old dots had float = false, which stole focus from regular windows.
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class = "^$", title = "^$",
        xwayland = true, float = true, fullscreen = false, pin = false,
    },
    no_focus = true,
})

--------------------------
---- FLOATING WINDOWS ----
--------------------------
-- Wi-Fi and Bluetooth menus (opened with win+Shift+N / win+Shift+B)
hl.window_rule({
    match = { title = "^(wlctl|bluetooth)$" },
    float = true, center = true, size = "870 550",
})

-- Symphony theme browser (win+Alt+I)
hl.window_rule({
    match = { title = "^symphony-browse$" },
    float = true, center = true, size = "1200 750",
})

-- Small utilities and system dialogs
hl.window_rule({
    match = { class = "^(blueman-manager|xdg-desktop-portal-gtk|polkit-gnome-authentication-agent-1|nmgui|Wiremix|com.github.wwmm.easyeffects)$" },
    float = true, center = true,
})

-- mpv: centered floating window
hl.window_rule({
    match = { class = "^mpv$" },
    float = true, center = true, size = "1280 720",
})

-- Picture-in-picture: small window pinned above everything
hl.window_rule({
    match = { title = "^(Picture.?in.?[Pp]icture)$" },
    float = true, pin = true, size = "600 338",
    keep_aspect_ratio = true, border_size = 0,
})

--------------
---- MISC ----
--------------
-- Hide Bitwarden from screen sharing
hl.window_rule({
    match = { class = "^Bitwarden$" },
    no_screen_share = true,
})
