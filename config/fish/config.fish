source ~/.config/fish/aliases.fish
source ~/.config/fish/env.fish

set -g fish_greeting ""
set -gx EDITOR nvim
set -gx SUDO_EDITOR nvim
set -gx VISUAL nvim
set -gx TERMINAL kitty
set -gx MANPAGER "nvim +Man!"

fish_default_key_bindings

fzf --fish | source
zoxide init fish | source
starship init fish | source

if status is-interactive
    fastfetch
end
