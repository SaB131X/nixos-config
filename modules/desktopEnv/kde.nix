# modules/desktopEnv/kde.nix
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

  options.kde = {
    rdp-server.enable = lib.mkEnableOption "KDE RDP server";
    rdp-client.enable = lib.mkEnableOption "RDP client";
    bluetooth.enable = lib.mkEnableOption "Bluetooth (Bluedevil)";
    audio.enable = lib.mkEnableOption "PipeWire audio";
  };
  
  config = lib.mkMerge [
    # Unconditional part
    {
      services = {
        desktopManager.plasma6 = {
          enable = true;
        };
        displayManager.sddm = {
          enable = true;
          wayland.enable = true;
        };
      };
      # XDG_PORTAL is used to display image on the screen
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
      };
      # Raw package actions
      environment = {
        systemPackages = with pkgs; [
          # KDE Utils
          kdePackages.kcalc
          kdePackages.kcharselect
          kdePackages.kclock
          kdePackages.ksystemlog
          kdePackages.sddm-kcm
          # kdePackages.krdp
          kdiff3
          # clipboards
          wayland-utils
          wl-clipboard
          xclip
          xdg-desktop-portal
        ];
        plasma6.excludePackages = with pkgs.kdePackages; [
          kpat
          kmines
          kmahjongg
          ksudoku
          kmail
        ];
      };
    }
    # RDP Server
    (lib.mkIf config.kde.rdp-server.enable {
      desktopEnv.rdp-server.enable = lib.mkDefault true;
    })
    # RDP Client
    (lib.mkIf config.kde.rdp-client.enable {
      desktopEnv.rdp-client.enable = lib.mkDefault true;
    })
    # Bluetooth
    (lib.mkIf config.kde.bluetooth.enable {
      desktopEnv.bluetooth.enable = lib.mkDefault true;
      environment.systemPackages = [ pkgs.kdePackages.bluedevil ];
    })
    # Audio
    (lib.mkIf config.kde.audio.enable {
      desktopEnv.audio.enable = lib.mkDefault true;
    })
  ];
}