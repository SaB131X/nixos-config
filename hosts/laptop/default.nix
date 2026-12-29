# hosts/laptop/default.nix
{ config, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./hardware-extras.nix
    ];

  # Bootloader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    # Use latest kernel.
    kernelPackages = pkgs.linuxPackages_latest;
  };
  
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  # this option makes your flake.lock autoupdate every time you do a rebuild
  system.autoUpgrade = {
    enable = true;
    dates = "weekly";
  };

  # Nvidia RTX 4070 support
  nvidia.laptop.enable = true;

  networking = {
    # That's your terminal invitation and it also shows in the network you're connected to.
    # Preferebly don't have same hostName on different hosts to avoid network collisions.
    hostName = "nixltp";
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ 24832 ];
    };
    # WG Quick / WG client
    wg-quick.interfaces.wg0 = {
      configFile = "/etc/wireguard/laptop.conf";
    };
  };

  # Set your time zone.
  time.timeZone = "Etc/GMT-7";

  # Enable KDE Desktop Environment
  kde = {
    rdp-server.enable = true;
    rdp-client.enable = true;
    bluetooth.enable = true;
    audio.enable = true;
  };
  
  widgets.nixdatifier.users = [ "sab131x" ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."sab131x" = {
    isNormalUser = true;
    description = "SaB131X";
    # wheel lets you use SUDO and networkmanager here is to manage network
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.zsh;
  };

  programs = {
    firefox.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };
    zsh.enable = true;
  };

  apps = with { thisUser = "sab131x"; }; {
    # linOffice = {
    #   users = [ thisUser ];
    #   portals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    # };
    zed.users = [ thisUser ];
  };

  environment = {
    systemPackages = with pkgs; [
      nh
    ];
  };

  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05";
}
