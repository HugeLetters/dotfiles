{
  description = "Home Manager for the Ubuntu laptop: user apps and CLI tools";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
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
          modules = [
            ./home.nix
            { home = { inherit username homeDirectory; }; }
          ];
        };
    };
}