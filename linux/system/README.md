# System files

Paths mirror `/`. [install.sh](../install.sh) copies them (step `system`) and asks before each group.

| File | What it does | Applies to |
|---|---|---|
| [90-touchpad-i2c-no-autosuspend.rules](etc/udev/rules.d/90-touchpad-i2c-no-autosuspend.rules) | keeps the touchpad's I2C controller awake, so the first touch after a pause isn't delayed | this laptop's hardware (`AMDI0010:03`); skipped elsewhere |
| [snapper/configs/root](etc/snapper/configs/root), [home](etc/snapper/configs/home) | snapshot limits: 5 hourly, 7 daily, 2 weekly, 1 monthly, 10 numbered | Btrfs only |
| [80snapper](etc/apt/apt.conf.d/80snapper) | a snapshot before and after every apt run | with snapper |
| [Zen's policies.json](var/lib/flatpak/extension/app.zen_browser.zen.systemconfig/x86_64/stable/policies/policies.json) | installs Bitwarden, Containerise, uBlock Origin and two YouTube playlist add-ons; leaves updates to Flatpak | Zen as a system Flatpak |

Restoring the policy file keeps add-ons that are already installed.
