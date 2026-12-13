{ pkgs, lib, vicinae, ... }:

let
  # niri's own niri-session, with the units under other names (niri-nix.service,
  # niri-nix-shutdown.target) that nothing else on the system uses. The GPU drivers come from
  # targets.genericLinux.gpu (/run/opengl-driver).
  niriNixSession = pkgs.runCommand "niri-nix-session" { } ''
    mkdir -p $out/bin
    sed -e 's/niri\.service/niri-nix.service/g' \
        -e 's/niri-shutdown\.target/niri-nix-shutdown.target/g' \
        -e 's/is-active niri-nix\.service/is-active niri-nix.service niri.service/' \
        -e 's#exec niri --session#exec ${pkgs.niri}/bin/niri --session#' \
        ${pkgs.niri}/bin/niri-session > $out/bin/niri-nix-session
    chmod +x $out/bin/niri-nix-session
  '';
in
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
    # niri's media keys call it
    playerctl
    ripgrep

    # Desktop: wallpaper daemon (tod-wallpaper), runtime of the shell in ../shell, launcher
    awww
    quickshell
    vicinae
    # The compositor, its portal config (share/xdg-desktop-portal/niri-portals.conf, found through
    # XDG_DATA_DIRS) and `niri msg`; niri starts xwayland-satellite from PATH for X11 apps
    niri
    xwayland-satellite
    # Started by /usr/local/bin/niri-nix-session (../system), the "Niri" login entry
    niriNixSession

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

  # Zen from the community flake (flake.nix). The profile isn't managed here: it lives in
  # ~/.config/zen (see ../README.md). Wayland and VA-API come by
  # default; the GPU drivers from targets.genericLinux.gpu, so no nixGL wrapper.
  programs.zen-browser = {
    enable = true;
    # Updates come from `nix flake update`, not from Zen
    policies = {
      DisableAppUpdate = true;
      DontCheckDefaultBrowser = true;
      # Installed once; updated by Zen like any add-on, and can be removed
      ExtensionSettings =
        let
          amo = slug: {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
          };
        in
        {
          "{446900e4-71c2-419f-a6a7-df9c091e268b}" = amo "bitwarden-password-manager";
          "containerise@kinte.sh" = amo "containerise";
          "uBlock0@raymondhill.net" = amo "ublock-origin";
          "{90244ff8-525e-4ae4-b286-579a26914225}" = amo "youtube-playlist-quick-delete";
          "{36d78ab3-8f38-444a-baee-cb4a0cadbf98}" = amo "youtube-playlist-duration-calc";
        };
    };
  };

  # Flatpaks that nixpkgs doesn't have, in the user installation. Leaves other Flatpaks alone.
  services.flatpak = {
    enable = true;
    uninstallUnmanaged = false;
    packages = [ "com.valvesoftware.SteamLink" ];
  };

  # Vicinae rescans apps only when a directory it watches changes. A switch swaps
  # ~/.nix-profile to new store paths, which it doesn't notice, so new apps were missing
  # until it restarted. A file created and removed in a watched directory triggers the rescan.
  home.activation.vicinaeRescanApps = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    apps="$HOME/.local/share/applications"
    run mkdir -p "$apps"
    run touch "$apps/.hm-rescan"
    run rm -f "$apps/.hm-rescan"
  '';

  # Vicinae's server, started with the session. Same unit as the one Vicinae ships, with the
  # Nix binary. Settings stay with stow (../config/vicinae).
  systemd.user.services.vicinae = {
    Unit = {
      Description = "Vicinae Launcher Daemon";
      Documentation = "https://docs.vicinae.com";
      After = [ "graphical-session.target" ];
      Requires = [ "dbus.socket" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${vicinae}/bin/vicinae server --replace";
      ExecReload = "/bin/kill -HUP $MAINPID";
      Restart = "always";
      RestartSec = 60;
      KillMode = "process";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
  # Lets Vicinae's browser extension talk to it (Zen reads ~/.mozilla like Firefox)
  home.file.".mozilla/native-messaging-hosts/com.vicinae.vicinae.json".source =
    "${vicinae}/lib/mozilla/native-messaging-hosts/com.vicinae.vicinae.json";

  # The units niri ships (niri.service, niri-shutdown.target) under other names, for niriNixSession.
  # No [Install]: only niri-nix-session starts them.
  systemd.user.services.niri-nix = {
    Unit = {
      Description = "A scrollable-tiling Wayland compositor (niri from Nix)";
      BindsTo = [ "graphical-session.target" ];
      Before = [ "graphical-session.target" "xdg-desktop-autostart.target" ];
      Wants = [ "graphical-session-pre.target" "xdg-desktop-autostart.target" ];
      After = [ "graphical-session-pre.target" ];
    };
    Service = {
      Slice = "session.slice";
      Type = "notify";
      ExecStart = "${pkgs.niri}/bin/niri --session";
    };
  };
  systemd.user.targets.niri-nix-shutdown.Unit = {
    Description = "Shutdown running niri session";
    DefaultDependencies = false;
    StopWhenUnneeded = true;
    Conflicts = [ "graphical-session.target" "graphical-session-pre.target" ];
    After = [ "graphical-session.target" "graphical-session-pre.target" ];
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