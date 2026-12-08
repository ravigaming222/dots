function monoff --wraps='hyprctl keyword monitor "eDP-1, disable"' --wraps='hyprctl dispatch monitor "eDP-1, disable"' --wraps='hyprctl eval "hl.monitor({ output = \\"eDP-1\\", mode = \\"disable\\" })"' --description 'alias monoff=hyprctl eval "hl.monitor({ output = \\"eDP-1\\", mode = \\"disable\\" })"'
    hyprctl eval "hl.monitor({ output = \"eDP-1\", mode = \"disable\" })" $argv
end
