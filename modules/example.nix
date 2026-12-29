# modules/hardware/GPUs/amdgpu/default.nix
# that is module input args, they're passed here by special and extraspecial args in the flake.
# you need you unpack them here because if you don't then the module won't see them.
{ lib, config, pkgs, ... }:

{
  # Options
  options.amdgpu = {
    polaris.enable = lib.mkEnableOption "Enables Polaris (RX400/500) fix for rocm";
    old.enable = lib.mkEnableOption "Enable support for older AMD GPUs (HD8000 and older)";
  };
  /* Tips:
  > Each file in nix is 'options' + 'config' underhood.
  > 'options' create variables accessible from other modules,
  > 'config' override these variables.
  > By default when you don't use 'options' + 'config' syntax (your starting configuration.nix file)
  > you just use 'nixpkgs' (system channel or flake input) as a source
  > of options(variables and their defaults), and the rest is evaluated as config. 
  > In our case we have unconditional and conditional parts of config.
  > mkMerge allows us to resolve that config as one argslist,
  > where some args won't appear if we don't turn them on
  */
  config = lib.mkMerge [
    # Unconditional part
    {
      # Graphics drivers
      boot.initrd.kernelModules = [ "amdgpu" ];
    }
    # Radeon HD 7k/8k tweaks
    /* Tips:
    >  lib.mkIf enables all of that for the host once amdgpu.old.enable = true;
    >  anywhere in the repo. Remember that it requires config as module inputs,
    >  usually 2nd line of that file.
    */
    (lib.mkIf config.amdgpu.old.enable {
      hardware.amdgpu.legacySupport.enable = true;
      nixpkgs.config = {
        /* Tips: 
        > lib.mkDefault and lib.mkForce both used to set value priority
        > to resolve which value use during eval
        > by default when you override one variable twice it gives you a fatal error
        > because it can't decide between 2 values with same priorities.
        > so we use 'default' and 'force' to solve it.
        > 'force' gives higher priorities, 'default' gives less priority
        > [ default < your value < force ]
        */
        allowUnfree = lib.mkDefault true;
      };
    })
  ];
}