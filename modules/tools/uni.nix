# modules/work/uni.nix
{ pkgs, lib, config, ... }:

{
  nixpkgs.config.allowUnfree = lib.mkDefault true;
  environment = {
    systemPackages = with pkgs; [
      libreoffice
    ];
  };
  fonts.packages = with pkgs; [
    corefonts
  ];
}