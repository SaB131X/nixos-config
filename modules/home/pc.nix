# modules/home/pc.nix
{ config, pkgs, lib, ... }:

{
  programs = {
    obsidian = {
      enable = true;
    };
    firefox.enable = true;
  };
}