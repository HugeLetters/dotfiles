# shell

A [Quickshell](https://quickshell.org) shell for niri: a top bar, notifications and a control centre. Replaces waybar and mako; niri starts it at login (`shell-start`). Locking stays with hyprlock and hypridle; the shell has no lock screen.

The first draft started from [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) v2.1.2 (MIT, see [CREDITS.md](CREDITS.md)). Upstream changes aren't merged in.

## Run by hand

Needs Quickshell 0.3 (`qs`). From a terminal inside the niri session:

```sh
qs -p ~/projects/dotfiles/linux/shell
```

Ctrl+C stops it. If mako (or anything else) owns the notifications bus, it keeps the notifications: this shell's notification server waits and takes over only once mako exits.

To screenshot it without touching the session (headless sway as the display, real data from niri and D-Bus):

```sh
scripts/preview.sh /tmp/shell.png "controlcenter toggle"
```

A `theme set` given to the preview is saved like any other.

## What it does

| Piece | Shows | Input |
|---|---|---|
| Bar | niri workspaces of its output, clock, tray, network, Bluetooth, volume, unread notifications, battery | click a workspace to focus it; click the status group to open the control centre; scroll on it for volume; tray: left click activates, right click opens the app's menu |
| Notifications | pop-ups top right, up to 4, sliding in from the right edge and out to it (200 ms); critical ones stay until dismissed; the rest hide after the app's timeout (6 s by default, paused while the pointer is on them) and stay in the control centre | click runs the default action; action buttons; × dismisses; drag right past a third of the width hides the pop-up (it stays in the control centre), a shorter drag springs back |
| Control centre | battery, session buttons, Wi-Fi, Bluetooth, do not disturb, power profile, output and mic volume, output device, media player, notification history | Esc or a click outside closes it; log out, restart and power off need a second click |

Lock in the control centre runs `loginctl lock-session`, which hypridle answers with hyprlock.

## IPC

```sh
qs -p ~/projects/dotfiles/linux/shell ipc call theme set light      # or dark; the choice persists
qs -p ~/projects/dotfiles/linux/shell ipc call theme list
qs -p ~/projects/dotfiles/linux/shell ipc call controlcenter toggle
qs -p ~/projects/dotfiles/linux/shell ipc call controlcenter openDetail wifi   # wifi, bt or audio
qs -p ~/projects/dotfiles/linux/shell ipc call notifications toggleDnd
qs -p ~/projects/dotfiles/linux/shell ipc call notifications clear
```

## Layout

```
shell.qml               entry: a bar per screen, notification pop-ups, IPC
Ipc.qml                 the qs ipc targets above
Common/Theme.qml        every colour, font, size, radius and duration; set(name)
Common/Palettes.js      the themes: `base` plus what each theme changes
Common/Panels.qml       which screen has the control centre open, and which list
Services/               one singleton per system: Niri, Audio (PipeWire), Network (NetworkManager),
                        Bt (BlueZ), Power (UPower, power profiles, session), Media (MPRIS), Notifications
Widgets/                Icon, Label, IconButton, TextButton, Slider, Tile, ListRow
Bar/                    Bar, Workspaces, Clock, Tray, StatusGroup
Notifications/          NotificationPopups, NotificationCard
ControlCenter/          ControlCenter and its sections
assets/fonts/           Material Symbols Rounded, cut to the icons in use (12 KB)
scripts/build-icons.py  re-cuts that font and Widgets/Glyphs.js when you need another icon
scripts/preview.sh      headless screenshot
```

Widgets and views read the look only from `Theme`, and system state only from `Services`. A new theme is an entry in [Common/Palettes.js](Common/Palettes.js); `theme set <name>` switches it live.

Icons are Material Symbols names (`Icon { icon: "wifi" }`). Only the names in [Widgets/Glyphs.js](Widgets/Glyphs.js) exist; add one to `ICONS` in [scripts/build-icons.py](scripts/build-icons.py) and run it with the full font from [google/material-design-icons](https://github.com/google/material-design-icons/tree/master/variablefont). Tray and notification icons come from the Yaru icon theme (`IconTheme` pragma in [shell.qml](shell.qml)).

## Removed from DankMaterialShell

The copy was 1542 files and 47 MB; this is 44 files and 200 KB. Kept, cut down: the niri event-stream handling and the reconnecting socket, the notification server setup, the control centre's tile-and-slider shape. The rest was dropped:

| Removed | Why |
|---|---|
| Lock screen, greeter, PAM, polkit agent | security-sensitive code stays with hyprlock, hypridle and the system |
| The Go CLI and everything on its socket (network, sessions, printing, plugins, updates) | Quickshell's own Networking, Bluetooth, UPower, PipeWire and MPRIS services cover what's kept |
| Material You, matugen, wallpaper colour extraction, shaders, blur | themes come from `Theme` instead (issues #2 and #4); blur and shaders cost too much on this iGPU |
| Settings UI and JSON settings | configuration is the code in this directory |
| Launcher, clipboard, dock, overview, dashboards, weather, calendar, lyrics, process list, desktop widgets, OSD, wallpaper | Vicinae, awww and tod-wallpaper do these, or they aren't wanted |
| Other compositors (Hyprland, Sway, labwc, Mango) | niri only |
| Translations, bundled fonts (25 MB), sounds | English only; system fonts (Ubuntu Sans) |

## Not done yet

- `scripts/preview.sh` needs headless sway, which is no longer installed.
- Notifications ran only on a private D-Bus session, since mako holds the name in the live one.
- The media card hasn't been seen: no player was running.
- No on-screen display for the volume and brightness keys (issue #6).
- Notification icons: an icon the theme names but can't load shows a placeholder square.
