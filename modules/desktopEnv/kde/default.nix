# modules/desktopEnv/kde/default.nix
{ lib, config, pkgs, ... }:

{
  options.kde = {
    rdp-server.enable = lib.mkEnableOption "KDE RDP server";
    rdp-client.enable = lib.mkEnableOption "RDP client";
    bluedevil.enable = lib.mkEnableOption "Bluetooth (Bluedevil)";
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
        plasma6.excludePackages = with pkgs; [
          kdePackages.kpat
          kdePackages.kmines
          kdePackages.kmahjongg
          kdePackages.ksudoku
        ];
      };
    }
    # RDP Server
    (lib.mkIf config.kde.rdp-server.enable {
      networking.firewall = {
        enable = true;
        allowedTCPPorts = [ 3389 ];
        allowedUDPPorts = [ 3389 ];
      };
      environment.systemPackages = [ pkgs.kdePackages.krdp ];
    })
    # RDP Client
    (lib.mkIf config.kde.rdp-client.enable {
      environment.systemPackages = [ pkgs.freerdp ];
    })
    # Bluetooth
    (lib.mkIf config.kde.bluedevil.enable {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
      environment.systemPackages = [ pkgs.kdePackages.bluedevil ];
    })
    # Audio
    (lib.mkIf config.kde.audio.enable {
      security.rtkit.enable = true;
      services = {
        pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
        };
      };
        # If you want to use JACK applications, uncomment this
        #jack.enable = true;
    })
  ];
}