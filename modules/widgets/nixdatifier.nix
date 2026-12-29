# modules/widgets/nixdatifier.nix
{ lib, config, pkgs, inputs, ... }:

{
  options.widgets.nixdatifier = {
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      # Some examples
      example = [ "sab131x" "alice" ];
      description = "List of users, which will get Nixdatifier instance from Home Manager";
    };
  };

  config = lib.mkIf (config.widgets.nixdatifier.users != []) {
    home-manager.users = lib.genAttrs config.widgets.nixdatifier.users (username: { ... }: {
      # Call home-manager here to declare nixdatifier (i plan to move it away later)
      imports = [
        inputs.nixdatifier.homeManagerModules.default
      ];
      programs.nixdatifier = {
        enable = true;
        autostart = true;
      };
    });
  };
}