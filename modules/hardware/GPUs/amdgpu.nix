# modules/hardware/GPUs/amdgpu/default.nix
{ lib, config, pkgs, ... }:

{
  options.amdgpu = {
    polaris.enable = lib.mkEnableOption "Enables Polaris (RX400/500) fix for rocm";
    old.enable = lib.mkEnableOption "Enable support for older AMD GPUs (HD8000 and older)";
  };
  
  config = lib.mkMerge [
    # Unconditional part
    {
      # Graphics drivers
      boot.initrd.kernelModules = [ "amdgpu" ];
      hardware = {
        graphics = {
          enable = true;
          # 32bit is exactly why you enabled decoding over 4G in uefi/bios
          enable32Bit = true;
        };
        # acceleration for general purpose computing (like blender, not games)
        amdgpu.opencl.enable = true;
      };
      # Set AMD driver for X11/Wayland
      services.xserver.videoDrivers = [ "amdgpu" ];
      nixpkgs.config = {
        allowUnfree = lib.mkDefault true;
        rocmSupport = lib.mkDefault true;
      };
    }
    # Polaris tweaks for ai and pro software
    (lib.mkIf config.amdgpu.polaris.enable {
      environment.variables = {
        ROC_ENABLE_PRE_VEGA = "1";
      };
    })
    # Radeon HD 7k/8k tweaks
    (lib.mkIf config.amdgpu.old.enable {
      hardware.amdgpu.legacySupport.enable = true;
      nixpkgs.config = {
        allowUnfree = lib.mkDefault true;
        rocmSupport = lib.mkForce false;
      };
    })
  ];
}