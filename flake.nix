{
  description = "Nixos config flake";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      # Use my fork until the pull request is approved
      url = "github:Kaizen86/plasma-manager/add-dolphin-app";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # For 'connor' host
    # Note: 26.11 gives an error during activation, so use this old version until it's fixed
    nixpkgs-droid.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager-droid = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-droid";
    };
    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/master";
      inputs.nixpkgs.follows = "nixpkgs-droid";
      inputs.home-manager.follows = "home-manager-droid";
    };
  };

  outputs = { nixpkgs, home-manager, ... }@inputs:
    let
      lib = nixpkgs.lib;
      customLib = import ./lib { inherit lib; };

    in {
      nixosConfigurations = import ./hosts {
        inherit inputs lib customLib;
        modules = [
          ./common

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.sharedModules = with inputs; [
              plasma-manager.homeModules.plasma-manager
            ];
          }

          inputs.nix-flatpak.nixosModules.nix-flatpak
        ];
      };

      # Default output for `nix build` makes a custom .iso
      packages.x86_64-linux.default = inputs.self.nixosConfigurations.iso.config.system.build.isoImage;

      nixOnDroidConfigurations = {
        connor = inputs.nix-on-droid.lib.nixOnDroidConfiguration {
           pkgs = import inputs.nixpkgs-droid { system = "aarch64-linux"; };
           extraSpecialArgs = {
             customLib = import ./lib {lib=inputs.nixpkgs-droid.lib;};
           };
           # I have attempted to include ./common for connor host but it just isn't happening. This makes sense; it's not a NixOS system.
           # I did at least manage to get its tweaked version of home-manager working for most user preferences. (the home.nix config import is in non-nixos/connor/configuration.nix)
           modules = [ ./non-nixos/connor ];
        };
      };

    };
}

