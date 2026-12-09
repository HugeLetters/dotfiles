# linux

Ubuntu 26.04 on Btrfs, with the [niri](https://github.com/niri-wm/niri) 26.04 compositor.

## What's in it

| Piece | Used for | Config |
|---|---|---|
| niri | compositor, built from its tag | [config/niri](config/niri/.config/niri/config.kdl): Mac-style touchpad; Mod+T terminal, Mod+D or Mod+Space launcher, Super+Alt+L lock; volume, media and brightness keys (holding brightness-down dims to the 1% floor and stops, a fresh press there turns the screen off, any key wakes it) |
| Vicinae | Raycast-like launcher | [config/vicinae](config/vicinae/.config/vicinae/settings.json): telemetry off |
| hyprlock | lock screen | [config/hypr](config/hypr/.config/hypr/hyprlock.conf) |
| hypridle | dims after 4 min, locks after 5, turns the display off after 7; locks before sleep | [config/hypridle](config/hypridle) |
| awww | draws the wallpaper and cross-fades between pictures | built from its tag |
| tod-wallpaper | desktop and lock wallpaper that follows the sun | [config/tod-wallpaper](config/tod-wallpaper) |
| shell | own Quickshell bar, notifications and control centre; niri starts it at login with `shell-start`, which runs `qs` from `~/.local/opt/quickshell` | [shell](shell/README.md), [config/shell](config/shell) |
| Quickshell | runtime of the shell, built from its tag | [packages/other.md](packages/other.md) |
| Ghostty | terminal (apt, Ubuntu archive); foot stays installed as a fallback | [config/ghostty](config/ghostty/.config/ghostty/config): no theme or font yet |
| xwayland-satellite | X11 apps under niri | built from its tag |
| Zen Browser | default browser (Flatpak) | [extensions policy](system/README.md) |
| snapper, grub-btrfs | Btrfs snapshots, bootable from GRUB | [system/](system/README.md) |

## Install

```sh
./install.sh              # every step, in order
./install.sh stow         # or only the steps you name
```

| Step | Does |
|---|---|
| `apt` | installs [packages/apt.txt](packages/apt.txt) and adds you to the `video` group for the brightness keys (reboot to apply) |
| `flatpak` | installs [packages/flatpak.txt](packages/flatpak.txt) and makes Zen the default browser |
| `build` | builds niri, xwayland-satellite and awww ([packages/other.md](packages/other.md)) |
| `quickshell` | builds Quickshell 0.3 into `~/.local/opt/quickshell` (`qs`), with the packages from [packages/apt-quickshell.txt](packages/apt-quickshell.txt) |
| `vicinae` | installs Vicinae under `~/.local` |
| `stow` | symlinks `config/*` into `$HOME` with GNU stow; a file already there is renamed to `*.pre-dotfiles` |
| `wallpapers` | downloads and renders the [wallpapers](wallpapers/sources.md) |
| `services` | enables the user services; masks `waybar.service` and `mako.service` so only the shell runs |
| `system` | copies [system/](system/README.md) files with sudo, asking before each |

Running it again is safe: finished work is skipped. Log out and pick **Niri** on the login screen.

The script was written from a working machine and hasn't been run on a fresh install.

## Back to waybar and mako

waybar and mako stay installed (`packages/apt.txt`). Revert the commit that switched to the shell, then `systemctl --user unmask mako.service`, restow, and start `waybar` and `mako`. The D-Bus override in [config/shell](config/shell) goes with the revert.

## Other

- Pick the wallpaper set: `echo coast > ~/.config/tod-wallpaper/set` (`mix` by default, `lakeside` or `coast`). The change shows at the next timer run.
- Vicinae rewrites `settings.json` when you change settings in its window, so check `git diff` afterwards.
- [scripts/touchpad-rate](scripts/touchpad-rate) measures the touchpad's report rate (run with sudo).
