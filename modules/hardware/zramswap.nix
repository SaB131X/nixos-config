# modules/hardware/zramswap/default.nix
{ lib, config, pkgs, ... }:

{
  options.zramswap = {
    ramtank.enable = lib.mkEnableOption "Zram Swap for cases when you can sac the latency for more swap size";
  };
  
  config = lib.mkMerge [
    # Unconditional part
    {
      boot = {
        # ZRAM swap tweaks
        kernel.sysctl = {
          "vm.swappiness" = lib.mkDefault 180;
          "vm.vfs_cache_pressure" = lib.mkDefault 50;
        };
      };
      # ZRAM setup
      zramSwap = {
        enable = lib.mkDefault true;
        priority = lib.mkDefault 100;
        algorithm = lib.mkDefault "lz4";
        memoryPercent = lib.mkDefault 50;
      };
    }
    # Setup for more ram
    (lib.mkIf config.zramswap.ramtank.enable {
      zramSwap = {
        algorithm = "zstd";
        memoryPercent = 100;
      };
    })
  ];
}