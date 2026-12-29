# modules/desktopEnv/cosmic.nix
# Somewhat ready
{ lib, config, pkgs, ... }:

{
  imports = [
    # Shared stuff
    ./shared/i18n.nix
    ./shared/fonts.nix
    # Options
    ./shared/rdp.nix
    ../services/bluetooth.nix
    ../services/audio.nix
  ];

  options.cosmic = {
    rdp-server.enable = lib.mkEnableOption "RDP server";
    rdp-client.enable = lib.mkEnableOption "RDP client";
    bluetooth.enable = lib.mkEnableOption "Bluetooth";
    audio.enable = lib.mkEnableOption "PipeWire audio";
  };

  config = lib.mkMerge [
    # Unconditional part
    {
      services = {
        desktopManager.cosmic = {
          enable = true;
        };
        displayManager.cosmic-greeter = {
          enable = true;
        };
        system76-scheduler.enable = true;
      };
      # Raw package actions
      environment = {
        systemPackages = with pkgs; [
          cosmic-ext-tweaks # for better customization
          # clipboards
          wl-clipboard
          xclip
        ];
        cosmic.excludePackages = with pkgs; [
          # cosmic-files # yazi used instead in modules/home/default.nix
          # but it offers dbus interface so firefox can show you dialog screen to select a file
          # or save smth in dir of your choice so don't disable it
          cosmic-term  # ghostty used instead in modules/home/default.nix
          cosmic-store # useless on nixos
          cosmic-wallpapers # use your own wallpapers
        ];
      };
    }
    # RDP Server
    (lib.mkIf config.cosmic.rdp-server.enable {
      desktopEnv.rdp-server.enable = lib.mkDefault true;
    })
    # RDP Client
    (lib.mkIf config.cosmic.rdp-client.enable {
      desktopEnv.rdp-client.enable = lib.mkDefault true;
    })
    # Bluetooth
    (lib.mkIf config.cosmic.bluetooth.enable {
      desktopEnv.bluetooth.enable = lib.mkDefault true;
    })
    # Audio
    (lib.mkIf config.cosmic.audio.enable {
      desktopEnv.audio.enable = lib.mkDefault true;
    })
  ];
}