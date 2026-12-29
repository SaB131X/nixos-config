# modules/services/bluetooth.nix
{ lib, config, pkgs, ... }:

{
  options.desktopEnv = {
    bluetooth.enable = lib.mkEnableOption "Bluetooth";
  };
  
  config = lib.mkMerge [
    # Bluetooth
    (lib.mkIf config.desktopEnv.bluetooth.enable {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    })
  ];
}