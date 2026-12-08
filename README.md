<div align="center">

# dots

My Hyprland setup on Arch. Quiet, light on RAM, nothing running that I didn't ask for.

![Arch](https://img.shields.io/badge/Arch-1793D1?style=flat-square&logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland_0.56-58E1FF?style=flat-square&logo=hyprland&logoColor=black)
![Lua config](https://img.shields.io/badge/config-Lua-2C2D72?style=flat-square&logo=lua&logoColor=white)
![License](https://img.shields.io/github/license/ravigaming222/dots?style=flat-square)

</div>

I used [Symphony](https://github.com/vyrx-dev/symphony) for a while. It got archived, so I
rewrote the Hyprland side from the stock config and kept the parts of Symphony I actually
liked: the themes and the theme switcher. Full credits are [below](#credits).

## What's in it

| | |
|---|---|
| WM | Hyprland 0.56, Lua config, started through uwsm |
| Bar | waybar, hidden until you want it (and not running while hidden) |
| Launcher, menus | rofi |
| Terminal, shell | kitty, fish + starship |
| Notifications, OSD | swaync, swayosd |
| Lock, idle | hyprlock, hypridle |
| Wallpaper | awww |
| Themes | 12 from Symphony plus a "dynamic" one that takes colors from your wallpaper (matugen) |

Small things I like about it:

- `win+T` floats a window at a quarter of the screen, centered, instead of its tiled size
- `win+Z` minimizes, `win+Shift+Z` brings it back
- `win+S/D/A` focus Steam / Discord / Telegram if they're open, launch them if not
- the keyboard switches to English when you focus kitty
- the wallpaper survives reboots, even when the USB-C monitor comes back under a new name

## Install

```sh
git clone https://github.com/ravigaming222/dots ~/dots
cd ~/dots
./install.sh --dry-run   # see what it would do first
./install.sh
```

It goes through these steps:

1. Checks you're on Arch and enables multilib if you say yes.
2. Looks at `lspci` and installs drivers for what it finds:
   - **NVIDIA** (RTX 20 / GTX 16 and newer): `nvidia-open-dkms`, kernel headers, `modeset=1`;
   - **AMD** and **Intel**: mesa and Vulkan;
   - hybrid **NVIDIA + AMD** laptops also get a udev rule so Hyprland renders on the NVIDIA card.
3. Installs the packages, plus `yay` if you have no AUR helper.
4. Moves whatever is already in `~/.config` to `~/.config-backup-<date>`, then copies the configs over.
5. Downloads the theme wallpapers (optional, about 170 MB).
6. Enables NetworkManager, bluetooth and sddm. If you already have a login manager, it leaves it alone.

Only want the configs? Run `./install.sh --dots-only`. That skips sudo and pacman.

After a reboot, pick **Hyprland (uwsm-managed)** on the login screen.

> [!NOTE]
> `hypr/monitors.lua` has my two screens in it (HDMI at 200 Hz, USB-C at 119 Hz).
> Any other screen falls back to its preferred mode, but you'll probably want to edit it.
> Run `hyprctl monitors` to see your output names.

## Keys

`win` is the Super key.

| Key | |
|---|---|
| `win+Enter` | terminal, opens in the folder of the focused one |
| `win+Space` | app launcher |
| `win+Shift+Space` | show / hide the bar |
| `win+V` | clipboard history |
| `win+Shift+S` | screenshot a region, saves it and copies it |
| `win+Q` / `win+Alt+K` | close / force kill |
| `win+T` `win+F` `win+M` | float / fullscreen / maximize |
| `win+Z` / `win+Shift+Z` | minimize / restore |
| `win+1..0` | workspaces, `+Shift` moves the window there |
| `win+arrows` or `hjkl` | focus, `+Shift` move, `+Ctrl` resize |
| `win+[` / `win+]` | send the window to the other monitor |
| `win+Ctrl+Shift+Space` | switch theme |
| `win+Alt+Space` | pick a wallpaper (from `~/Wallpapers` and the themes) |
| `win+Shift+N` / `win+Shift+B` | Wi-Fi / Bluetooth |
| `win+Ctrl+I` | turn auto-lock off and on |
| `win+Esc` | power menu |

All of them are in [`config/hypr/binds.lua`](config/hypr/binds.lua).

## Layout

```
config/   goes to ~/.config
local/    Symphony's theme engine, goes to ~/.local/share/symphony and ~/.local/bin
LICENSES/ licenses of the parts that aren't mine
```

## Credits

- [Symphony](https://github.com/vyrx-dev/symphony) by **vyrx-dev**: themes, the theme engine,
  and the kitty, rofi, swaync, swayosd and matugen configs. I used the
  [caviarcbr fork](https://github.com/caviarcbr/symphony), which keeps it working on Hyprland 0.56. MIT.
- [LazyVim starter](https://github.com/LazyVim/starter) by **folke**: the nvim config. Apache-2.0.
- The default Hyprland config, which `hypr/` started from.

[LICENSES/](LICENSES/README.md) has the exact file list for each one.

## License

My parts are under [MIT](LICENSE). Everything else keeps its own license, see [Credits](#credits).
