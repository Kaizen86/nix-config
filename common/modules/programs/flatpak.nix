{ config, lib, pkgs, ... }:

let
  cfg = config.programs.flatpaks;

  # Create pair of options for each flatpak
  mkFlatpakOption = name: id: {
    enable = lib.mkEnableOption "Flatpak version of ${name}";
    id = lib.mkOption {
      type = lib.types.str;
      description = "Flatpak ID to use when installing ${name}";
      default = id;
    };
  };

  cfgValues = builtins.attrValues cfg;
  anyFlatpakEnabled = builtins.any (i: i==true)
    (map (f: f.enable)
    cfgValues);

in {
  options.programs.flatpaks = {
    surfshark = mkFlatpakOption "Surfshark" "com.surfshark.Surfshark";
    ktailctl = mkFlatpakOption "KTailctl" "org.fkoehler.KTailctl";
  };

  config = lib.mkMerge [
    (lib.mkIf anyFlatpakEnabled {
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
        config.common.default = [ "kde" ];
      };

      services.flatpak = {
        enable = true;
        uninstallUnmanaged = lib.mkDefault true;
        packages = map (p: p.id)
          (builtins.filter (p: p.enable)
          cfgValues);
      };

      # If KTailctl is installed, it only makes sense to install Tailscale as a dependency
      services.tailscale = lib.mkIf cfg.ktailctl.enable {
        enable = true;
      };
    })

    {
      # Enable weekly automatic updates
      services.flatpak.update.auto.enable = true;

      # I would also like these enabled by default.
      programs.flatpaks = with lib; {
        surfshark.enable = true;
        ktailctl.enable = true;
      };
    }
  ];
}
