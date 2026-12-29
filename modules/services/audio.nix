# modules/services/audio.nix
{ lib, config, pkgs, ... }:

{
  options.desktopEnv = {
    audio.enable = lib.mkEnableOption "PipeWire audio";
  };
  
  config = lib.mkMerge [
    # Audio
    (lib.mkIf config.desktopEnv.audio.enable {
      security.rtkit.enable = lib.mkDefault true;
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