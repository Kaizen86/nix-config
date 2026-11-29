# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ lib, pkgs, ... }:

{
  imports = [
    ./modules
    ./user
    ./packages.nix
  ];

  # Enable flakes :)
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  main-user.enable = true;
  main-user.userName = "kaizen";

  services = {
    # Make power button _always_ shutdown system
    # FIXME This doesn't work??
    # wow is that a CamelCase in my Nix? who put that there >w<
    logind.settings.Login.powerKey = "poweroff";

    # X11 windowing system
    xserver = {
      enable = true;

      # Configure keymap in X11
      xkb = {
        layout = "gb";
        variant = "";
      };

    };

    # Enable the Plasma desktop environment
    desktopManager.plasma6.enable = lib.mkDefault true;

    # Enable the KDE Plasma Desktop Environment as default option.
    displayManager.sddm.enable = lib.mkDefault true;
    displayManager.defaultSession = lib.mkDefault "plasma";

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true; # Use Pipewire's emulation of PulseAudio
    };

    # Disable regular PulseAudio because I'm using Pipewire
    pulseaudio.enable = false;

    # Enable Multicast DNS to access machines by hostname
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
        disable-user-service-publishing = false;
      };
    };
  };

  # Enable RealtimeKit so Pipewire can acquire realtime priority
  security.rtkit.enable = true;
}
