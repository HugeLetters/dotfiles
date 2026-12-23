#!/usr/bin/env bash
# Sets up the machine described in README.md. Safe to run again.
# Usage: ./install.sh [--yes] [step...]   (--yes or DOTFILES_YES=1 answers every question "yes")
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
src="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-src"
all_steps=(apt nix stow wallpapers services system)

say() { printf '\n== %s\n' "$*"; }
yes=${DOTFILES_YES:-}
ask() {
  local reply
  [[ -z $yes ]] || { printf '%s [y/N] y\n' "$1"; return 0; }
  read -r -p "$1 [y/N] " reply
  [[ $reply == [yY]* ]]
}
list() { grep -vE '^[[:space:]]*(#|$)' "$here/packages/$1"; }

step_apt() {
  sudo apt-get update
  list apt.txt | xargs sudo apt-get install -y
  # brightnessctl writes the backlight as the video group; takes effect after a reboot
  sudo usermod -aG video "$USER"
}

step_nix() {
  ask "Install Nix and apply the Home Manager config in nix/ (user apps and CLI tools)?" || return 0
  if [[ ! -x /nix/var/nix/profiles/default/bin/nix ]]; then
    if [[ $(findmnt -no FSTYPE /) == btrfs ]] && ! findmnt /nix >/dev/null &&
      ask "Put /nix on its own Btrfs subvolume @nix first, so snapshots and rollbacks of / leave it alone?"; then
      nix_subvolume
    fi
    # The official installer (NixOS/nix-installer); undo with: /nix/nix-installer uninstall
    local dir
    dir=$(mktemp -d)
    curl -fsSL -o "$dir/nix-installer" https://channels.nixos.org/nix-latest/nix-installer
    sh "$dir/nix-installer" install --no-confirm --enable-flakes
    rm -r "$dir"
  fi
  set +u
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
  # Vicinae comes from its own flake; its binary cache saves building it
  if ! grep -q vicinae.cachix.org /etc/nix/nix.custom.conf 2>/dev/null; then
    printf '%s\n' 'extra-substituters = https://vicinae.cachix.org' \
      'extra-trusted-public-keys = vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc=' |
      sudo tee -a /etc/nix/nix.custom.conf >/dev/null
    sudo systemctl restart nix-daemon
  fi
  # --impure: the flake reads USER and HOME instead of committing them
  nix run "$here/nix#home-manager" -- switch --flake "$here/nix#default" --impure
  # Points /run/opengl-driver at the host's GPU drivers for Nix GUI apps (targets.genericLinux.gpu)
  sudo "$HOME/.nix-profile/bin/non-nixos-gpu-setup"
  # Zen from nix/home.nix
  xdg-settings set default-web-browser zen-beta.desktop
  # The Nix Vicinae runs its input server (snippets, paste) from /run/wrappers, a NixOS path.
  # It needs no privileges beyond /dev/uinput, which the input group can write.
  echo "L /run/wrappers/bin/vicinae-input-server - - - - $HOME/.nix-profile/libexec/vicinae/vicinae-input-server" |
    sudo tee /etc/tmpfiles.d/vicinae-input-server.conf >/dev/null
  sudo systemd-tmpfiles --create /etc/tmpfiles.d/vicinae-input-server.conf
  sudo usermod -aG input "$USER"
  # Login entry "Niri": niri from Home Manager
  if ask "Add the Niri login entry (niri from Nix) to the login screen?"; then
    sudo install -m755 "$here/system/usr/local/bin/niri-nix-session" /usr/local/bin/niri-nix-session
    sudo install -m644 "$here/system/usr/share/wayland-sessions/niri.desktop" /usr/share/wayland-sessions/niri.desktop
  fi
}

# Creates the @nix subvolume beside @ and mounts it at /nix with the same options as /
nix_subvolume() {
  local uuid opts mnt
  uuid=$(findmnt -no UUID /)
  opts=$(findmnt -sno OPTIONS /)
  if [[ ! $opts =~ (^|,)subvol=/?@(,|$) ]]; then
    echo "/ isn't on a subvolume named @ in fstab; skipping @nix" >&2
    return
  fi
  opts=$(sed -E 's/(^|,)subvolid=[0-9]+//; s#(^|,)subvol=/?@(,|$)#\1subvol=@nix\2#; s/^,//' <<<"$opts")
  mnt=$(mktemp -d)
  sudo mount -o subvolid=5 "UUID=$uuid" "$mnt"
  sudo btrfs subvolume create "$mnt/@nix"
  sudo umount "$mnt"
  rmdir "$mnt"
  sudo mkdir -p /nix
  echo "UUID=$uuid /nix btrfs $opts 0 0" | sudo tee -a /etc/fstab
  sudo systemctl daemon-reload
  sudo mount /nix
}

step_stow() {
  local pkg file target
  for pkg in "$here"/config/*/; do
    pkg=${pkg%/}
    # stow refuses to replace real files, so move them aside first
    while IFS= read -r -d '' file; do
      target=$HOME/${file#"$pkg"/}
      if [[ -e $target && ! $target -ef $file ]]; then
        mv -v "$target" "$target.pre-dotfiles"
      fi
    done < <(find "$pkg" -type f -not -path '*/__pycache__/*' -print0)
    # --no-folding: link files, not folders, so apps don't write into the repo
    stow --no-folding --restow --ignore='__pycache__' --dir="$here/config" --target="$HOME" "${pkg##*/}"
  done
}

step_wallpapers() {
  "$here/scripts/fetch-wallpapers.sh"
  # creates current.jpg and lock.jpg, so hyprlock and gdm have a picture before the first niri login
  "$here/config/tod-wallpaper/.local/bin/tod-wallpaper"
}

step_services() {
  systemctl --user daemon-reload
  # niri's config starts the shell (shell-start) instead; packaged units of the old bar and notifiers
  # would start a second one, and mako would take org.freedesktop.Notifications from the shell
  systemctl --user mask waybar.service mako.service
  systemctl --user enable tod-wallpaper-bg.service tod-wallpaper.timer hypridle.service
}

step_system() {
  local sys=$here/system

  if [[ -e /sys/devices/platform/AMDI0010:03 ]] && ask "Keep the touchpad's I2C controller awake (udev rule)?"; then
    sudo install -m644 "$sys/etc/udev/rules.d/90-touchpad-i2c-no-autosuspend.rules" /etc/udev/rules.d/
    sudo udevadm control --reload
    sudo udevadm trigger --subsystem-match=platform
  fi

  if [[ $(findmnt -no FSTYPE /) == btrfs ]] && ask "Set up snapper snapshots, also taken around apt runs?"; then
    sudo apt-get install -y snapper btrfs-progs inotify-tools
    local name path
    for name in root home; do
      path=/
      if [[ $name == home ]]; then
        path=/home
        [[ $(findmnt -no FSTYPE /home) == btrfs ]] || continue
      fi
      sudo test -e "/etc/snapper/configs/$name" || sudo snapper -c "$name" create-config "$path"
      sudo install -m640 "$sys/etc/snapper/configs/$name" "/etc/snapper/configs/$name"
    done
    sudo install -m644 "$sys/etc/apt/apt.conf.d/80snapper" /etc/apt/apt.conf.d/
    sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer

    if [[ ! -x /usr/bin/grub-btrfsd ]] && ask "Add snapshots to the GRUB menu (grub-btrfs)?"; then
      mkdir -p "$src"
      [[ -d $src/grub-btrfs ]] || git clone --depth 1 https://github.com/Antynea/grub-btrfs "$src/grub-btrfs"
      sudo make -C "$src/grub-btrfs" install
      sudo systemctl enable --now grub-btrfsd.service
    fi
  fi

  if [[ -x /usr/share/gdm/generate-config ]] && ask "Use the time-of-day wallpaper on the login screen (gdm)?"; then
    sudo install -m644 "$sys/etc/systemd/system/tod-wallpaper-login@."{path,service} /etc/systemd/system/
    sudo install -Dm644 "$sys/usr/share/gdm/dconf/95-tod-wallpaper" /usr/share/gdm/dconf/95-tod-wallpaper
    sudo systemctl daemon-reload
    sudo systemctl enable --now "tod-wallpaper-login@$USER.path"
    [[ ! -e ~/.local/share/tod-wallpaper/lock.jpg ]] || sudo systemctl start "tod-wallpaper-login@$USER.service"
    # Compiles the greeter's dconf database; gdm reads it at the next login screen
    sudo /usr/share/gdm/generate-config
  fi

  if ask "Start hypridle only in niri sessions (not in gdm's greeter)?"; then
    sudo install -Dm644 "$sys/etc/systemd/user/hypridle.service.d/niri-only.conf" /etc/systemd/user/hypridle.service.d/niri-only.conf
  fi

}

[[ $EUID -ne 0 ]] || { echo "Run as your own user; the script calls sudo itself." >&2; exit 1; }
if [[ ${1:-} == --yes || ${1:-} == -y ]]; then
  yes=1
  shift
fi
steps=("$@")
((${#steps[@]})) || steps=("${all_steps[@]}")
for step in "${steps[@]}"; do
  [[ " ${all_steps[*]} " == *" $step "* ]] || { echo "Unknown step: $step (one of: ${all_steps[*]})" >&2; exit 1; }
done
for step in "${steps[@]}"; do
  say "$step"
  "step_$step"
done
