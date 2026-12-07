{ pkgs, lib, pluckCommon, ... }@inputs:

let
  homeCfg = lib.filterAttrsRecursive
    (name: value:
      # Some home-manager configuration keys are not valid in nix-on-droid, so filter them out before ingesting
      !builtins.elem name [
        "imports"
        "username"
        "homeDirectory"
      ]
    )
    (pluckCommon /user/home.nix);

  homeOverrides = import ./home.nix inputs;

  patchedHomeCfg = lib.attrsets.recursiveUpdate homeCfg homeOverrides;

in {
  # Backup etc files instead of failing to activate generation if a file already exists in /etc
  environment.etcBackupExtension = ".bak";

  nix.package = pkgs.nixVersions.nix_2_34;

  # Set nix channel to locked version
  #nix.nixPath = [ "nixpkgs=${pkgs.outPath}" ];
  nix.nixPath = [ "nixpkgs=flake:nixpkgs" ];

  # Read the changelog before changing this value
  system.stateVersion = "24.05";

  # Set up nix for flakes
  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  # Set your time zone
  #time.timeZone = "Europe/Berlin";

  home-manager.config = patchedHomeCfg;
  #home-manager.useGlobalPkgs = true; # don't need this i think...
  home-manager.useUserPackages = true;
}
