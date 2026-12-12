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
| xdg-desktop-portal | portal for apps (Ubuntu's, GNOME and GTK backends) | [config/portal](config/portal): starts the GTK backend before the portal, so a backend request left over from logout can't stall apps for 2 min after login |
| Quickshell | runtime of the shell, built from its tag | [packages/other.md](packages/other.md) |
| Nix, Home Manager | user apps and CLI tools, on Ubuntu (not NixOS) | [nix/home.nix](nix/home.nix); see [Apps](#apps) |
| Ghostty | terminal (Nix); foot stays installed as a fallback | [config/ghostty](config/ghostty/.config/ghostty/config): no theme or font yet |
| xwayland-satellite | X11 apps under niri | built from its tag |
| Zen Browser | default browser (Nix) | [nix/home.nix](nix/home.nix): extensions policy; see [Apps](#apps) |
| snapper, grub-btrfs | Btrfs snapshots, bootable from GRUB | [system/](system/README.md) |

## Install

```sh
./install.sh              # every step, in order
./install.sh stow         # or only the steps you name
```

| Step | Does |
|---|---|
| `apt` | installs [packages/apt.txt](packages/apt.txt) and adds you to the `video` group for the brightness keys (reboot to apply) |
| `nix` | asks, then installs Nix with the [official installer](https://github.com/NixOS/nix-installer) (on Btrfs, first offers `/nix` its own subvolume `@nix`), applies [nix/home.nix](nix/home.nix) with Home Manager, sets up GPU drivers for Nix apps and makes Zen the default browser |
| `flatpak` | installs [packages/flatpak.txt](packages/flatpak.txt): the old Zen Flatpak, until it's removed; other Flatpaks come from `nix` ([nix/home.nix](nix/home.nix)) |
| `build` | builds niri, xwayland-satellite and awww ([packages/other.md](packages/other.md)) |
| `quickshell` | builds Quickshell 0.3 into `~/.local/opt/quickshell` (`qs`), with the packages from [packages/apt-quickshell.txt](packages/apt-quickshell.txt) |
| `vicinae` | installs Vicinae under `~/.local` |
| `stow` | symlinks `config/*` into `$HOME` with GNU stow; a file already there is renamed to `*.pre-dotfiles` |
| `wallpapers` | downloads and renders the [wallpapers](wallpapers/sources.md) |
| `services` | enables the user services; masks `waybar.service` and `mako.service` so only the shell runs |
| `system` | copies [system/](system/README.md) files with sudo, asking before each |

Running it again is safe: finished work is skipped. Log out and pick **Niri** on the login screen.

The script was written from a working machine and hasn't been run on a fresh install.

## Apps

Apps and CLI tools come from [nixpkgs](https://search.nixos.org/packages) through Home Manager, listed in [nix/home.nix](nix/home.nix). Configs stay with stow; don't set `programs.<app>` options for an app that has a folder in [config/](config).

Discord, Krita, Kdenlive and Smile are there too. Steam Link isn't in nixpkgs, so [nix-flatpak](https://github.com/gmodena/nix-flatpak) installs it as a user Flatpak (`services.flatpak.packages`); it never uninstalls Flatpaks that aren't listed. Nix apps see Ubuntu's fonts, icons, locales and terminfo (`targets.genericLinux`, a fontconfig drop-in).

Discord runs with `--no-sandbox`, as the snap did (Ubuntu's AppArmor blocks Chromium's sandbox) and without the FHS wrapper (bubblewrap is blocked too), so Krisp noise suppression doesn't load. Sign in with the QR code; passkeys don't work in Discord on Linux.

Zen isn't in nixpkgs: it comes from the community [zen-browser-flake](https://github.com/0xc000022070/zen-browser-flake) (`beta`, Zen's stable release), with its policies (extensions, no self-update) in `programs.zen-browser.policies`. Home Manager doesn't manage the profile: it is `~/.config/zen`, copied from the Flatpak's `~/.var/app/app.zen_browser.zen/.zen` without the `lock` files, with `Default=1` on the copied profile in `profiles.ini` (the Nix wrapper sets `MOZ_LEGACY_PROFILES=1`, so Zen ignores the per-install `installs.ini`). The Flatpak and its data stay as a backup until the Nix Zen is confirmed.

Add or remove an app: edit `home.packages` in [nix/home.nix](nix/home.nix), then apply it:

```sh
home-manager switch --flake ~/projects/dotfiles/linux/nix#default --impure
```

`--impure` lets the flake read `USER` and `HOME`. A new app's menu entry shows in Vicinae and `xdg-terminal-exec` after the next login.

Old generations: a weekly user timer (`nix-keep-generations`) keeps the current Home Manager generation and the 2 before it, then runs `nix-store --gc`. Run it now with `systemctl --user start nix-keep-generations`.

Update every app: `nix flake update --flake ~/projects/dotfiles/linux/nix`, then switch. If Home Manager then warns that the GPU drivers are outdated, run `sudo non-nixos-gpu-setup`; Nix GUI apps get the GPU through it.

Roll back: `home-manager generations` lists earlier versions; run `<path>/activate` from a line to go back to it. Commit `flake.lock` once an update works.

Remove Nix entirely: `/nix/nix-installer uninstall`.

## Back to waybar and mako

waybar and mako stay installed (`packages/apt.txt`). Revert the commit that switched to the shell, then `systemctl --user unmask mako.service`, restow, and start `waybar` and `mako`. The D-Bus override in [config/shell](config/shell) goes with the revert.

## Other

- Pick the wallpaper set: `echo coast > ~/.config/tod-wallpaper/set` (`mix` by default, `lakeside` or `coast`). The change shows at the next timer run.
- Vicinae rewrites `settings.json` when you change settings in its window, so check `git diff` afterwards.
- [scripts/touchpad-rate](scripts/touchpad-rate) measures the touchpad's report rate (run with sudo).
