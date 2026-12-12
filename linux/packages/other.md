# Software that isn't packaged

[install.sh](../install.sh) installs each of these.

| What | Version | How |
|---|---|---|
| [niri](https://github.com/niri-wm/niri) | tag `v26.04` | `cargo build --release`, then the binary and session files go into `/usr/local`, `/etc/systemd/user` and `/usr/share/wayland-sessions` |
| [xwayland-satellite](https://github.com/Supreeeme/xwayland-satellite) | tag `v0.8.3` | `cargo install`, binary copied to `/usr/local/bin` |
| [grub-btrfs](https://github.com/Antynea/grub-btrfs) | main branch | `make install` |
