# modules/desktopEnv/cosmic/default.nix
# Somewhat ready
{ lib, config, pkgs, ... }:

{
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
          kdiff3 # file comparison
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
      networking.firewall = {
        enable = true;
        allowedTCPPorts = [ 3389 ];
        allowedUDPPorts = [ 3389 ];
      };
      environment.systemPackages = [ pkgs.kdePackages.krdp ];
    })
    # RDP Client
    (lib.mkIf config.cosmic.rdp-client.enable {
      # doesn't require firewall setting,
      # only server must have ports opened 
      environment.systemPackages = [ pkgs.freerdp ];
    })
    # Bluetooth
    (lib.mkIf config.cosmic.bluetooth.enable {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    })
    # Audio
    (lib.mkIf config.cosmic.audio.enable {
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