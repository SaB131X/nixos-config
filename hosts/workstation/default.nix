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

  # AMD RX500 support
  amdgpu.polaris.enable = true;

  networking = {
    # That's your terminal invitation and it also shows in the network you're connected to.
    # Preferebly don't have same hostName on different hosts to avoid network collisions.
    hostName = "nixws";
    networkmanager.enable = true;
    firewall = {
      enable = true;
    };
  };

  # Set your time zone.
  time.timeZone = "Etc/GMT-7";

  # Enable Cosmic Desktop Environment
  cosmic = {
    rdp-client.enable = true;
    audio.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."sab131x" = {
    isNormalUser = true;
    description = "SaB131X";
    # wheel lets you use SUDO and networkmanager here is to manage network
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.zsh;
  };

  programs = {
    steam = {
      enable = true;
      extraCompatPackages = with pkgs; [ proton-ge-bin ];
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
    };
    gamemode.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };
    zsh.enable = true;
  };

  apps = with { thisUser = "sab131x"; }; {
    zed.users = [ thisUser ];
    obs-studio.users = [ thisUser ];
  };

  environment = {
    systemPackages = with pkgs; [
      # games
      deadlock-mod-manager
      # coding
      ilspycmd
      # artwork
      pixelorama
      gimp
      # system tools
      nh
      qdiskinfo
      gsmartcontrol
      # flake: github:Daaboulex/OCCT-nix
    ];
  };

  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "27.05";
}
