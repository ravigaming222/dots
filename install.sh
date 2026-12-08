#!/usr/bin/env bash
# Installs these dots on Arch Linux.
#
#   ./install.sh              full install: drivers, packages, dots, services
#   ./install.sh --dots-only  only copy configs (no sudo, no pacman)
#   ./install.sh --dry-run    print what would happen, change nothing
#   ./install.sh -y           don't ask, take the defaults
#
# Anything it replaces in ~/.config goes to ~/.config-backup-<date> first.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.config-backup-$STAMP"

# Theme wallpapers live in the Symphony repo (too heavy to copy here).
# Pinned to the commit these themes were taken from.
SYMPHONY_URL="https://github.com/caviarcbr/symphony.git"
SYMPHONY_REV="8f7a2fdc7dee1d077c6f84acf4681d2aafcfdd57"

DRY=0 YES=0 DOTS_ONLY=0
for arg in "$@"; do
    case "$arg" in
        --dry-run)   DRY=1 ;;
        --dots-only) DOTS_ONLY=1 ;;
        -y|--yes)    YES=1 ;;
        -h|--help)   sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $arg (see --help)" >&2; exit 1 ;;
    esac
done

# --- helpers ----------------------------------------------------------------

bold=$'\e[1m' dim=$'\e[2m' red=$'\e[31m' green=$'\e[32m' yellow=$'\e[33m' reset=$'\e[0m'
step() { printf '\n%s==> %s%s\n' "$bold" "$*" "$reset"; }
info() { printf '    %s\n' "$*"; }
ok()   { printf '    %s✓%s %s\n' "$green" "$reset" "$*"; }
warn() { printf '    %s!%s %s\n' "$yellow" "$reset" "$*"; }
die()  { printf '%serror:%s %s\n' "$red" "$reset" "$*" >&2; exit 1; }

# run a command, or just print it in --dry-run
run() {
    if (( DRY )); then
        printf '    %s$ %s%s\n' "$dim" "$*" "$reset"
    else
        "$@"
    fi
}

# write stdin to a root-owned file
write_root() {
    if (( DRY )); then
        printf '    %s$ sudo tee %s%s\n' "$dim" "$1" "$reset"; sed 's/^/      /'
    else
        sudo tee "$1" >/dev/null
    fi
}

# ask "question" default(y/n)
ask() {
    local q=$1 def=${2:-y} reply
    if (( YES )); then [[ $def == y ]]; return; fi
    local hint="[Y/n]"; [[ $def == n ]] && hint="[y/N]"
    read -rp "    $q $hint " reply
    reply=${reply:-$def}
    [[ ${reply,,} == y* ]]
}

have() { command -v "$1" &>/dev/null; }

# --- checks -----------------------------------------------------------------

step "Checking the system"
[[ -f /etc/arch-release ]] || die "this is for Arch Linux only"
(( EUID != 0 )) || die "run it as your normal user, not root (it calls sudo itself)"
ok "Arch Linux, user $USER"
(( DRY )) && warn "dry run: nothing will be changed"

PACMAN_PKGS=()
AUR_PKGS=()

if (( ! DOTS_ONLY )); then
    have sudo || die "sudo is missing: pacman -S sudo, then add yourself to wheel"
    (( DRY )) || sudo -v || die "sudo didn't work"

    # --- multilib (Steam and 32-bit drivers need it) -------------------------
    if grep -q '^\[multilib\]' /etc/pacman.conf; then
        MULTILIB=1; ok "multilib is enabled"
    elif ask "Enable the multilib repo? (needed for Steam and 32-bit game libs)" y; then
        run sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
        MULTILIB=1; ok "multilib enabled"
    else
        MULTILIB=0; warn "multilib stays off, skipping 32-bit packages and Steam"
    fi

    step "Updating the system"
    run sudo pacman -Syu --noconfirm
    run sudo pacman -S --needed --noconfirm base-devel git pciutils

    # --- GPU drivers ----------------------------------------------------------
    step "Looking at your GPU"
    if have lspci; then
        gpus=$(lspci -D | grep -Ei 'vga|3d|display' || true)
    else
        gpus=""
        (( DRY )) && warn "pciutils isn't installed yet, so the GPU can't be detected in a dry run"
    fi
    [[ -n $gpus ]] && printf '%s\n' "$gpus" | sed 's/^/    /'

    nvidia=$(grep -i nvidia <<<"$gpus" || true)
    # case-sensitive on purpose: "Corporation" contains "ati"
    amd=$(grep -E 'AMD|ATI|Advanced Micro Devices' <<<"$gpus" || true)
    intel=$(grep -i intel <<<"$gpus" || true)

    if [[ -n $amd ]]; then
        PACMAN_PKGS+=(mesa vulkan-radeon)
        (( MULTILIB )) && PACMAN_PKGS+=(lib32-mesa lib32-vulkan-radeon)
        ok "AMD: mesa + vulkan-radeon"
    fi
    if [[ -n $intel ]]; then
        PACMAN_PKGS+=(mesa vulkan-intel intel-media-driver)
        (( MULTILIB )) && PACMAN_PKGS+=(lib32-mesa lib32-vulkan-intel)
        ok "Intel: mesa + vulkan-intel + intel-media-driver"
    fi
    if [[ -n $nvidia ]]; then
        # The open kernel module only supports Turing (RTX 20 / GTX 16) and newer.
        # lspci shows the chip name: TU1xx, GA1xx, AD1xx, GB2xx...
        if grep -Eq '\b(TU|GA|AD|GB)[0-9]{3}' <<<"$nvidia"; then
            PACMAN_PKGS+=(nvidia-open-dkms nvidia-utils nvidia-settings egl-wayland libva-nvidia-driver)
            (( MULTILIB )) && PACMAN_PKGS+=(lib32-nvidia-utils)
            # dkms needs headers for every installed kernel
            for k in linux linux-lts linux-zen linux-hardened; do
                pacman -Q "$k" &>/dev/null && PACMAN_PKGS+=("$k-headers")
            done
            NVIDIA=1
            ok "NVIDIA: nvidia-open-dkms (+ headers for your kernels)"
        else
            NVIDIA=0
            warn "NVIDIA card older than Turing, the open driver won't work on it."
            warn "Install the legacy driver by hand, see https://wiki.archlinux.org/title/NVIDIA"
        fi
    else
        NVIDIA=0
    fi
    [[ -z $gpus ]] && warn "no GPU found by lspci, skipping drivers"

    # --- packages -------------------------------------------------------------
    PACMAN_PKGS+=(
        # desktop
        hyprland hyprlock hypridle uwsm xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
        waybar rofi swaync swayosd awww polkit-gnome qt5-wayland qt6-wayland
        # session and system
        sddm pipewire pipewire-pulse pipewire-alsa wireplumber
        networkmanager bluez bluez-utils xdg-user-dirs
        # bits the binds and scripts call
        kitty grim slurp wl-clipboard cliphist libnotify jq playerctl pamixer
        bluetui wiremix btop imagemagick matugen
        # shell
        fish starship zoxide fzf eza fastfetch neovim lazygit yazi
        # fonts
        ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
    )
    AUR_PKGS+=(bibata-cursor-theme-bin wlctl-bin)

    step "Optional apps (the win+key binds open these)"
    ask "Firefox (win+W)?" y && PACMAN_PKGS+=(firefox)
    ask "Telegram (win+A)?" y && PACMAN_PKGS+=(telegram-desktop)
    ask "Vesktop / Discord (win+D, from the AUR)?" y && AUR_PKGS+=(vesktop-bin)
    if (( MULTILIB )); then
        ask "Steam (win+S)?" y && PACMAN_PKGS+=(steam)
    fi

    step "Installing packages"
    run sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"

    # --- AUR ------------------------------------------------------------------
    if have yay; then AUR=yay
    elif have paru; then AUR=paru
    else
        step "No AUR helper found, building yay"
        tmp=$(mktemp -d)
        run git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (( DRY )) || (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
        AUR=yay
    fi
    step "Installing AUR packages with $AUR"
    run "$AUR" -S --needed --noconfirm "${AUR_PKGS[@]}"

    # --- driver settings ------------------------------------------------------
    if (( NVIDIA )); then
        step "NVIDIA settings"
        printf 'options nvidia_drm modeset=1 fbdev=1\n' | write_root /etc/modprobe.d/nvidia.conf
        ok "modeset on (/etc/modprobe.d/nvidia.conf)"

        # Hybrid NVIDIA + AMD: give the cards fixed names so uwsm/env-hyprland
        # can tell aquamarine to render on NVIDIA. cardN numbers change between boots.
        if [[ -n $amd ]]; then
            nv_addr=$(awk 'NR==1{print $1}' <<<"$nvidia")
            amd_addr=$(awk 'NR==1{print $1}' <<<"$amd")
            write_root /etc/udev/rules.d/99-gpu-names.rules <<EOF
KERNEL=="card*", KERNELS=="$nv_addr", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu"
KERNEL=="card*", KERNELS=="$amd_addr", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/amd-igpu"
EOF
            ok "hybrid laptop: /dev/dri/nvidia-dgpu and /dev/dri/amd-igpu after reboot"
        fi
    fi
fi

# --- dots -------------------------------------------------------------------

step "Copying configs"
mkdir_p() { run mkdir -p "$@"; }
mkdir_p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share" "$HOME/Wallpapers"

for src in "$REPO"/config/*/; do
    name=$(basename "$src")
    dst="$HOME/.config/$name"
    if [[ -e $dst || -L $dst ]]; then
        mkdir_p "$BACKUP"
        run mv "$dst" "$BACKUP/$name"
        info "${dim}old $name moved to $BACKUP${reset}"
    fi
    run cp -a "$src" "$dst"
    ok "$name"
done

# Symphony theme engine and its helper scripts
run rm -rf "$HOME/.local/share/symphony"
run cp -a "$REPO/local/share/symphony" "$HOME/.local/share/symphony"
run cp -a "$REPO"/local/bin/. "$HOME/.local/bin/"
ok "theme engine -> ~/.local/share/symphony"

# --- wallpapers for the themes ------------------------------------------------

THEMES="$HOME/.config/symphony/themes"
if ask "Download the theme wallpapers from Symphony? (~170 MB)" y; then
    step "Fetching wallpapers"
    tmp=$(mktemp -d)
    if (( DRY )); then
        run git -C "$tmp" fetch --depth 1 "$SYMPHONY_URL" "$SYMPHONY_REV"
    elif git -C "$tmp" init -q &&
         git -C "$tmp" remote add origin "$SYMPHONY_URL" &&
         git -C "$tmp" sparse-checkout set --no-cone '/themes/*/backgrounds/' &&
         git -C "$tmp" fetch -q --depth 1 --filter=blob:none origin "$SYMPHONY_REV" &&
         git -C "$tmp" checkout -q FETCH_HEAD; then
        for bg in "$tmp"/themes/*/backgrounds; do
            theme=$(basename "$(dirname "$bg")")
            [[ -d $THEMES/$theme ]] || continue
            cp -a "$bg" "$THEMES/$theme/"
        done
        ok "wallpapers copied"
    else
        warn "couldn't download them, themes will work without wallpapers"
    fi
    rm -rf "$tmp"
fi

# --- default theme ----------------------------------------------------------

step "Setting the default theme"
run ln -sfn "$THEMES/default" "$HOME/.config/symphony/current"
(( DRY )) || echo default > "$HOME/.config/symphony/.current-theme"
if [[ -f $HOME/.config/starship.toml && ! -L $HOME/.config/starship.toml ]]; then
    mkdir_p "$BACKUP"; run mv "$HOME/.config/starship.toml" "$BACKUP/"
fi
run ln -sf "$HOME/.config/symphony/current/starship.toml" "$HOME/.config/starship.toml"
first_wall=$(find "$THEMES/default/backgrounds" -type f 2>/dev/null | sort -V | head -1 || true)
if [[ -n $first_wall ]]; then
    run ln -sfn "backgrounds/$(basename "$first_wall")" "$THEMES/default/wallpaper"
fi
ok "default (switch later with win+Ctrl+Shift+Space)"

# --- services and shell -----------------------------------------------------

if (( ! DOTS_ONLY )); then
    step "Services"
    run sudo systemctl enable NetworkManager.service bluetooth.service
    # Don't fight an existing login manager (gdm, ly, greetd...)
    if systemctl is-enabled -q display-manager.service 2>/dev/null; then
        dm=$(basename "$(readlink -f /etc/systemd/system/display-manager.service)" .service)
        ok "keeping your login manager ($dm)"
    else
        run sudo systemctl enable sddm.service
        ok "sddm enabled"
    fi
    run xdg-user-dirs-update

    if [[ $(getent passwd "$USER" | cut -d: -f7) != */fish ]] && ask "Make fish your login shell?" y; then
        run chsh -s /usr/bin/fish
    fi
fi

step "Done"
info "Reboot, then pick ${bold}Hyprland (uwsm-managed)${reset} on the login screen."
info "win+Space opens apps, win+Enter a terminal, win+Shift+Space the bar."
[[ -d $BACKUP ]] && info "Your old configs are in $BACKUP"
info "Screens other than mine fall back to auto, tweak ~/.config/hypr/monitors.lua"
exit 0
