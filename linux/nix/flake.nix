{
  description = "Home Manager for the Ubuntu laptop: user apps and CLI tools";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Declarative Flatpaks (user installation) for what nixpkgs doesn't have
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    # Zen isn't in nixpkgs. Community flake with a Home Manager module (policies, wrapper)
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Vicinae from its own flake, pinned to the release tag. nixpkgs lags a version behind.
    # No `follows`: its own nixpkgs keeps the binaries in vicinae.cachix.org usable
    # (the cache is added to /etc/nix/nix.custom.conf, see ../README.md)
    vicinae.url = "github:vicinaehq/vicinae/v0.31.0";
  };

  outputs =
    { nixpkgs, home-manager, nix-flatpak, zen-browser, vicinae, ... }:
    let
      system = "x86_64-linux";
      # Unfree packages are allowed one by one
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) [ "discord" "discord-unwrapped" ];
      };
      # Read from the environment so nothing personal is committed; needs --impure
      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";
    in
    {
      # Pinned to the lock file, so the first switch doesn't need home-manager installed
      packages.${system}.home-manager = home-manager.packages.${system}.home-manager;

      homeConfigurations.default =
        assert username != "" && homeDirectory != "" || throw "run with --impure so USER and HOME are visible";
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs.vicinae = vicinae.packages.${system}.default;
          modules = [
            nix-flatpak.homeManagerModules.nix-flatpak
            # beta = Zen's stable release, not the nightly twilight
            zen-browser.homeModules.beta
            ./home.nix
            { home = { inherit username homeDirectory; }; }
          ];
        };
    };
}