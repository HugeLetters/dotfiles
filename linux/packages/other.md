# Software that isn't packaged

[install.sh](../install.sh) installs each of these.

| What | Version | How |
|---|---|---|
| [niri](https://github.com/niri-wm/niri) | tag `v26.04` | `cargo build --release`, then the binary and session files go into `/usr/local`, `/etc/systemd/user` and `/usr/share/wayland-sessions` |
| [xwayland-satellite](https://github.com/Supreeeme/xwayland-satellite) | tag `v0.8.3` | `cargo install`, binary copied to `/usr/local/bin` |
| [awww](https://codeberg.org/LGFae/awww) | tag `v0.12.1` | `cargo build --release`, `awww` and `awww-daemon` copied to `~/.local/bin` |
| [Vicinae](https://docs.vicinae.com/install/script) | latest (0.31 when written) | its install script with `--prefix ~/.local` |
| [grub-btrfs](https://github.com/Antynea/grub-btrfs) | main branch | `make install` |
| [Quickshell](https://github.com/quickshell-mirror/quickshell) | tag `v0.3.2` | `cmake` build into `~/.local/opt/quickshell`; `qs` links to its binary |
