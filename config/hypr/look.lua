-- Look and feel: borders, rounding, blur, shadows, animations
-- https://wiki.hypr.land/Configuring/Basics/Variables/

---------------------------------
---- COLORS FROM SYMPHONY THEME ----
---------------------------------
-- `symphony switch` repoints ~/.config/symphony/current -> Hyprland reloads its config.
-- colors.lua defines the globals secondary / outline_variant and the shadow.
-- pcall: if the theme file is missing, don't crash — use fallback colors.
package.path = package.path .. ";" .. os.getenv("HOME") .. "/.config/symphony/current/hypr/theme/?.lua"
local ok = pcall(require, "colors")
local active_col   = (ok and secondary)       or "rgba(d8a078aa)"
local inactive_col = (ok and outline_variant) or "rgba(2e2520ff)"

hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 6,
        border_size = 2,
        col = {
            active_border   = active_col,
            inactive_border = inactive_col,
        },
        resize_on_border = true, -- drag window borders with the mouse to resize
        layout = "dwindle",
    },

    decoration = {
        rounding = 3,
        -- No global transparency: windows are opaque.
        -- Only kitty is transparent (background_opacity in kitty.conf),
        -- so blur is actually computed only behind it.
        blur = {
            enabled = true,
            size    = 1,
            passes  = 3,
            noise      = 0.0117,
            contrast   = 0.8916,
            brightness = 0.8172,
            popups  = false, -- don't blur popup menus
            xray    = false,
        },
    },

    animations = {
        enabled = true,
    },
})

----------------
---- LAYERS ----
----------------
-- Appear animations only, no blur (blur is for the terminal only)
hl.layer_rule({ match = { namespace = "rofi" },                  animation = "slide bottom" })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, animation = "slide right" })
hl.layer_rule({ match = { namespace = "selection" },             no_anim = true }) -- slurp selection box for screenshots

--------------------
---- ANIMATIONS ----
--------------------
-- Curves and animations from the old dots, without the rotating border (borderangle)
hl.curve("water",        { type = "bezier", points = { {0.22, 0.9},  {0.36, 1.0}  } })
hl.curve("flow",         { type = "bezier", points = { {0.25, 0.1},  {0.25, 1.0}  } })
hl.curve("ripple",       { type = "bezier", points = { {0.33, 0.0},  {0.2, 1.0}   } })
hl.curve("stream",       { type = "bezier", points = { {0.4, 0.0},   {0.4, 1.0}   } })
hl.curve("cascade",      { type = "bezier", points = { {0.19, 1.0},  {0.22, 1.0}  } })
hl.curve("md3_standard", { type = "bezier", points = { {0.2, 0.0},   {0.0, 1.0}   } })
hl.curve("md3_accel",    { type = "bezier", points = { {0.3, 0.0},   {0.8, 0.15}  } })
hl.curve("overshot",     { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05}  } })
-- Spring for moving/resizing windows (win+M, win+F, win+T, minimize/restore).
-- dampening 31 ≈ critical damping (2·√stiffness): the window settles smoothly WITHOUT bouncing.
-- (the default config uses 24.2 — below critical, hence the "springy" overshoot)
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 238.1191, dampening = 31 })

hl.animation({ leaf = "windows",          enabled = true, speed = 4.79, spring = "easy" })
-- Open/close: a subtle pop-in (popin 95%) instead of sliding in from the screen edge
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 2.5, bezier = "md3_standard", style = "popin 95%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.0, bezier = "md3_accel",    style = "popin 95%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "fade",             enabled = true, speed = 2.4, bezier = "water" })
hl.animation({ leaf = "fadeIn",           enabled = true, speed = 2.0, bezier = "cascade" })
hl.animation({ leaf = "fadeOut",          enabled = true, speed = 1.8, bezier = "ripple" })
hl.animation({ leaf = "fadeDim",          enabled = true, speed = 2.0, bezier = "water" })
hl.animation({ leaf = "fadeSwitch",       enabled = true, speed = 1.4, bezier = "flow" })
hl.animation({ leaf = "layersIn",         enabled = true, speed = 1.5, bezier = "overshot",  style = "popin 80%" })
hl.animation({ leaf = "layersOut",        enabled = true, speed = 1.3, bezier = "md3_accel", style = "popin 90%" })
hl.animation({ leaf = "layers",           enabled = true, speed = 1.5, bezier = "md3_standard" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 1.5, bezier = "flow" })
hl.animation({ leaf = "border",           enabled = true, speed = 2.9, bezier = "water" })
hl.animation({ leaf = "borderangle",      enabled = false })
