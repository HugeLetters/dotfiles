# linux

Ubuntu 26.04 on Btrfs, with the [niri](https://github.com/niri-wm/niri) 26.04 compositor.

## What's in it

| Piece | Used for | Config |
|---|---|---|
| niri | compositor, from Nix, started by the "Niri" login entry (see [Niri from Nix](#niri-from-nix)) | [config/niri](config/niri/.config/niri/config.kdl): Mac-style touchpad; Mod+T terminal, Mod+D or Mod+Space launcher, Super+Alt+L lock; volume, media and brightness keys (holding brightness-down dims to the 1% floor and stops, a fresh press there turns the screen off, any key wakes it) |
| Vicinae | Raycast-like launcher (Nix, from its own flake) | [config/vicinae](config/vicinae/.config/vicinae/settings.json): telemetry off |
| hyprlock | lock screen | [config/hypr](config/hypr/.config/hypr/hyprlock.conf) |
| hypridle | dims after 4 min, locks after 5, turns the display off after 7; locks before sleep | [config/hypridle](config/hypridle) |
| awww | draws the wallpaper and cross-fades between pictures | Nix |
| tod-wallpaper | desktop, lock and login wallpaper that follows the sun | [config/tod-wallpaper](config/tod-wallpaper) |
| shell | own Quickshell bar, notifications and control centre; niri starts it at login with `shell-start`, which runs `qs` from Nix | [shell](shell/README.md), [config/shell](config/shell) |
| xdg-desktop-portal | portal for apps (Ubuntu's, GNOME and GTK backends) | [config/portal](config/portal): starts the GTK backend before the portal, so a backend request left over from logout can't stall apps for 2 min after login |
| Quickshell | runtime of the shell (Nix) | [nix/home.nix](nix/home.nix) |
| Nix, Home Manager | user apps and CLI tools, on Ubuntu (not NixOS) | [nix/home.nix](nix/home.nix); see [Apps](#apps) |
| Ghostty | terminal (Nix); foot stays installed as a fallback | [config/ghostty](config/ghostty/.config/ghostty/config): no theme or font yet |
| xwayland-satellite | X11 apps under niri | from Nix; niri finds it on `PATH` |
| Zen Browser | default browser (Nix) | [nix/home.nix](nix/home.nix): extensions policy; see [Apps](#apps) |
| snapper, grub-btrfs | Btrfs snapshots, bootable from GRUB | [system/](system/README.md) |

## Install

```sh
./install.sh              # every step, in order
./install.sh stow         # or only the steps you name
./install.sh --yes        # answer every question yes (or DOTFILES_YES=1), for unattended runs
```

| Step | Does |
|---|---|
| `apt` | installs [packages/apt.txt](packages/apt.txt) and adds you to the `video` group for the brightness keys (reboot to apply) |
| `nix` | asks, then installs Nix with the [official installer](https://github.com/NixOS/nix-installer) (on Btrfs, first offers `/nix` its own subvolume `@nix`), applies [nix/home.nix](nix/home.nix) with Home Manager, sets up GPU drivers for Nix apps, makes Zen the default browser, adds Vicinae's binary cache and the link its input server needs, and the "Niri" login entry |
| `stow` | symlinks `config/*` into `$HOME` with GNU stow; a file already there is renamed to `*.pre-dotfiles` |
| `wallpapers` | downloads and renders the [wallpapers](wallpapers/sources.md) |
| `services` | enables the user services; masks `waybar.service` and `mako.service` so only the shell runs |
| `system` | copies [system/](system/README.md) files with sudo, asking before each |

Running it again is safe: finished work is skipped. Log out and pick **Niri** on the login screen.

Tested from scratch on a fresh Ubuntu 26.04 VM (ext4, so the Btrfs parts skip themselves): `ubuntu-desktop-minimal`, then `./install.sh --yes` twice; niri started from gdm autologin. The Btrfs, snapper and touchpad parts need real hardware.

## Apps

Apps and CLI tools come from [nixpkgs](https://search.nixos.org/packages) through Home Manager, listed in [nix/home.nix](nix/home.nix). Configs stay with stow; don't set `programs.<app>` options for an app that has a folder in [config/](config).

Discord, Krita, Kdenlive and Smile are there too, and the desktop pieces: Quickshell (the shell's runtime), awww (wallpaper), playerctl (media keys) and Vicinae. Steam Link isn't in nixpkgs, so [nix-flatpak](https://github.com/gmodena/nix-flatpak) installs it as a user Flatpak (`services.flatpak.packages`); it never uninstalls Flatpaks that aren't listed. Nix apps see Ubuntu's fonts, icons, locales and terminfo (`targets.genericLinux`, a fontconfig drop-in).

Discord runs with `--no-sandbox`, as the snap did (Ubuntu's AppArmor blocks Chromium's sandbox) and without the FHS wrapper (bubblewrap is blocked too), so Krisp noise suppression doesn't load. Sign in with the QR code; passkeys don't work in Discord on Linux.

Zen isn't in nixpkgs: it comes from the community [zen-browser-flake](https://github.com/0xc000022070/zen-browser-flake) (`beta`, Zen's stable release), with its policies (extensions, no self-update) in `programs.zen-browser.policies`. Home Manager doesn't manage the profile: it is `~/.config/zen`. It was copied from the old Flatpak's `~/.var/app/app.zen_browser.zen/.zen` without the `lock` files, with `Default=1` on that profile in `profiles.ini` (the Nix wrapper sets `MOZ_LEGACY_PROFILES=1`, so Zen ignores the per-install `installs.ini`).

Vicinae isn't current in nixpkgs, so it comes from its own flake, pinned to a release tag in `flake.nix`, with its binary cache (`vicinae.cachix.org` in `/etc/nix/nix.custom.conf`, added by step `nix`). Its unit `vicinae.service` is in `home.nix`. The Nix package starts its input server (snippets, paste into apps) from `/run/wrappers/bin`, a NixOS path, so `/etc/tmpfiles.d/vicinae-input-server.conf` links it there; it needs `/dev/uinput`, which the `input` group can write.

Vicinae only rescans apps when a directory it watches changes, and a switch doesn't touch one, so `home.nix` creates and removes a file in `~/.local/share/applications` after every switch. New apps show in Vicinae right away.

Add or remove an app: edit `home.packages` in [nix/home.nix](nix/home.nix), then apply it:

```sh
home-manager switch --flake ~/projects/dotfiles/linux/nix#default --impure
```

`--impure` lets the flake read `USER` and `HOME`. A new app's menu entry shows in Vicinae and `xdg-terminal-exec` after the next login.

Old generations: a weekly user timer (`nix-keep-generations`) keeps the current Home Manager generation and the 2 before it, then runs `nix-store --gc`. Run it now with `systemctl --user start nix-keep-generations`.

Update every app: `nix flake update --flake ~/projects/dotfiles/linux/nix`, then switch. If Home Manager then warns that the GPU drivers are outdated, run `sudo non-nixos-gpu-setup`; Nix GUI apps get the GPU through it.

Roll back: `home-manager generations` lists earlier versions; run `<path>/activate` from a line to go back to it. Commit `flake.lock` once an update works.

Remove Nix entirely: `/nix/nix-installer uninstall`.

## Niri from Nix

Home Manager installs niri and xwayland-satellite from nixpkgs. The **Niri** login entry (`/usr/share/wayland-sessions/niri.desktop`, installed by step `nix`) runs `/usr/local/bin/niri-nix-session`, which runs niri's own `niri-session` with the units renamed to `niri-nix.service` and `niri-nix-shutdown.target` (Home Manager writes them to `~/.config/systemd/user`). Nix niri gets the GPU drivers from `/run/opengl-driver` (`targets.genericLinux.gpu`) and its portal config from `~/.nix-profile/share/xdg-desktop-portal/niri-portals.conf`, found through `XDG_DATA_DIRS`.

niri's `PATH` includes `~/.nix-profile/bin`, so `niri msg` and `xwayland-satellite` resolve there.

If it doesn't start, pick **Ubuntu** at the login screen and check `journalctl --user -u niri-nix`.

## Back to waybar and mako

waybar and mako stay installed (`packages/apt.txt`). Revert the commit that switched to the shell, then `systemctl --user unmask mako.service`, restow, and start `waybar` and `mako`. The D-Bus override in [config/shell](config/shell) goes with the revert.

## Other

- Pick the wallpaper sets: `echo coast > ~/.config/tod-wallpaper/set` for the desktop and `echo lakeside > ~/.config/tod-wallpaper/lock-set` for the lock and login screens (`mix`, `hakodate`, `lakeside` or `coast`). The repo sets `mix` and `hakodate`; without `lock-set` all screens use the desktop set. The change shows at the next timer run. Both files are links into the repo, so this edits the repo's copy.
- Set `rotation` changes the pictures daily: mixed days (a photo per phase from `~/.local/share/tod-wallpaper/pool/<phase>/*.jpg`, plus `mix`) alternate with scene days (one folder `days/<name>/<phase>.jpg` all day). `tod-wallpaper --next` skips the current picture, `--status` shows what's up and when it changes. The top of [the script](config/tod-wallpaper/.local/bin/tod-wallpaper) has the rules.
- Vicinae rewrites `settings.json` when you change settings in its window, so check `git diff` afterwards.
- [scripts/touchpad-rate](scripts/touchpad-rate) measures the touchpad's report rate (run with sudo).
