# modules/home/pc.nix
{ config, pkgs, lib, ... }:

{
  imports = [
    ./default.nix
  ];
  programs = {
    obsidian = {
      enable = true;
    };
    firefox.enable = true;
    nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        # clientMod = "sunbird";
      };
    };
  };
  xdg.configFile."cosmic/com.system76.CosmicSettings.Shortcuts/v1/system_actions".text = ''
    {
      Terminal: "ghostty",
    }
  '';
}
