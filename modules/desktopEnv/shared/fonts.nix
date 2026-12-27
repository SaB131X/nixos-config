# modules/desktopEnv/shared/fonts.nix
{...}:

{
  # Extra symbols
  fonts.packages = with pkgs;[
    nerd-fonts.symbols-only
  ];
}