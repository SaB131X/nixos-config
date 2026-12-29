# modules/desktopEnv/shared/fonts.nix
{ pkgs, ... }:

{
  # Extra symbols
  fonts.packages = with pkgs;[
    nerd-fonts.symbols-only
  ];
}