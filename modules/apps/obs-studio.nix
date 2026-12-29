# modules/apps/obs-studio.nix
{ config, pkgs, lib, ... }:

{
  options.apps.obs-studio = {
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      # Some examples
      example = [ "sab131x" "alice" ];
      description = "List of users, which will get OBS instance from Home Manager";
    };
  };
  config = lib.mkIf (config.apps.obs-studio.users != []) {
    home-manager.users = lib.genAttrs config.apps.obs-studio.users (username: { ... }: {
      programs.obs-studio = {
        enable = true;
        plugins = [
          
        ];
      };
    });
    programs.obs-studio.enableVirtualCamera = true;
  };
}