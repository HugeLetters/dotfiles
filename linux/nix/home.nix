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
  ];

  # Configs stay with stow (../config) for now: don't add programs.<app> settings
  # or xdg.configFile entries for files stow already links.
}