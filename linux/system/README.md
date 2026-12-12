# System files

Paths mirror `/`. [install.sh](../install.sh) copies them (step `system`) and asks before each group.

| File | What it does | Applies to |
|---|---|---|
| [90-touchpad-i2c-no-autosuspend.rules](etc/udev/rules.d/90-touchpad-i2c-no-autosuspend.rules) | keeps the touchpad's I2C controller awake, so the first touch after a pause isn't delayed | this laptop's hardware (`AMDI0010:03`); skipped elsewhere |
| [snapper/configs/root](etc/snapper/configs/root), [home](etc/snapper/configs/home) | snapshot limits: 5 hourly, 7 daily, 2 weekly, 1 monthly, 10 numbered | Btrfs only |
| [80snapper](etc/apt/apt.conf.d/80snapper) | a snapshot before and after every apt run | with snapper |
| [tod-wallpaper-login@.path](etc/systemd/system/tod-wallpaper-login@.path), [.service](etc/systemd/system/tod-wallpaper-login@.service), [95-tod-wallpaper](usr/share/gdm/dconf/95-tod-wallpaper) | the login screen shows the same time-of-day wallpaper as the lock screen: when `current.jpg` changes, a service running as the user copies it to `/var/lib/tod-wallpaper/login.jpg`, which gdm can read | gdm; seen at the next login screen |
| [hypridle niri-only.conf](etc/systemd/user/hypridle.service.d/niri-only.conf) | starts hypridle only in niri sessions; without it gdm's greeter also starts it and it crash-loops for lack of a config | every user, including gdm's greeter |
| [Zen's policies.json](var/lib/flatpak/extension/app.zen_browser.zen.systemconfig/x86_64/stable/policies/policies.json) | installs Bitwarden, Containerise, uBlock Origin and two YouTube playlist add-ons; leaves updates to Flatpak | the Zen system Flatpak only; remove with it. The Nix Zen's policies are in [nix/home.nix](../nix/home.nix) |

Restoring the policy file keeps add-ons that are already installed.
