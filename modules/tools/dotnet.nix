# modules/work/csharp.nix
{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      ilspycmd
    ];
  };
}