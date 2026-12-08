-- Input: keyboard, mouse, touchpad
-- https://wiki.hypr.land/Configuring/Basics/Variables/

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:alt_shift_toggle,caps:none", -- Alt+Shift: switch layout, CapsLock disabled
        repeat_rate  = 35,
        repeat_delay = 300,
        numlock_by_default = true,

        follow_mouse = 1,     -- focus follows the cursor
        sensitivity  = 0.40,

        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.4,
        },
    },
    cursor = {
        inactive_timeout = 1, -- hide the cursor after 1 s of inactivity
    },
    misc = {
        key_press_enables_dpms   = true, -- a key press wakes the screen
        mouse_move_enables_dpms  = true, -- mouse movement wakes the screen
    },
})

-- Three-finger swipe: switch workspaces
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
