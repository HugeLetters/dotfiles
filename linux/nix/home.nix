{ pkgs, ... }:

{
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  # Ubuntu, not NixOS: XDG_DATA_DIRS for .desktop files, and the GPU drivers that
  # Nix GUI apps load from /run/opengl-driver (`targets.genericLinux.gpu`, on by default
  # here; it needs one `sudo non-nixos-gpu-setup`, see ../README.md)
  targets.genericLinux.enable = true;

  # Install an app: add it here and run `home-manager switch --flake ~/projects/dotfiles/linux/nix#default --impure`.
  # Find names at https://search.nixos.org/packages
  home.packages = with pkgs; [
    # CLI
    fd
    ffmpeg
    gitleaks
    jq
    ripgrep

    # GUI
    ghostty
    kdePackages.kdenlive
    krita
    smile
    (discord.override {
      # The default FHS wrapper needs bubblewrap with user namespaces, which Ubuntu's AppArmor
      # blocks for Nix's bwrap. Without it Krisp noise suppression doesn't load.
      useFHSEnv = false;
      # Wayland when there is one (the snap ran with use-x11=false)
      # --no-sandbox as the snap had: Ubuntu's AppArmor blocks Chromium's user-namespace sandbox
      commandLineArgs = "--ozone-platform-hint=auto --no-sandbox";
    })
  ];

  # Nix apps see Ubuntu's fonts: the Nix fontconfig only knows its own paths
  fonts.fontconfig.enable = true;
  xdg.configFile."fontconfig/conf.d/20-ubuntu-fonts.conf".text = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <dir>/usr/share/fonts</dir>
      <dir>/usr/local/share/fonts</dir>
    </fontconfig>
  '';

  # Flatpaks that nixpkgs doesn't have, in the user installation. Zen stays a system Flatpak
  # from install.sh (flatpak.txt), so never uninstall what isn't listed here.
  services.flatpak = {
    enable = true;
    uninstallUnmanaged = false;
    packages = [ "com.valvesoftware.SteamLink" ];
  };

  # Keep the current Home Manager generation and the 2 before it, weekly, then collect garbage.
  # Own units because `nix.gc` expires by age, not by count. Only this user's profiles.
  systemd.user.services.nix-keep-generations = {
    Unit.Description = "Keep 3 Nix generations and collect garbage";
    Service = {
      Type = "oneshot";
      ExecStart = toString (pkgs.writeShellScript "nix-keep-generations" ''
        set -eu
        nix=/nix/var/nix/profiles/default/bin
        profiles=$HOME/.local/state/nix/profiles
        for p in home-manager profile; do
          if [ -e "$profiles/$p" ]; then
            "$nix/nix-env" --profile "$profiles/$p" --delete-generations +3
          fi
        done
        "$nix/nix-store" --gc
      '');
    };
  };
  systemd.user.timers.nix-keep-generations = {
    Unit.Description = "Weekly Nix generation cleanup";
    Timer = {
      OnCalendar = "weekly";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # Configs stay with stow (../config) for now: don't add programs.<app> settings
  # or xdg.configFile entries for files stow already links.
}