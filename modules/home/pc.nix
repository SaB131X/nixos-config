# modules/home/pc.nix
{ config, pkgs, lib, ... }:

{
  programs = {
    obsidian = {
      enable = true;
    };
    firefox.enable = true;
    ghostty = {
      settings = {
        background-opacity = 1.0;
      };
    };
  };
  xdg.configFile."cosmic/com.system76.CosmicSettings.Shortcuts/v1/system_actions".text = ''
    {
      Terminal: "ghostty",
    }
  '';
}
