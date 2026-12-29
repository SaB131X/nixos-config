# modules/network/zapret2/default.nix
{ lib, config, pkgs, inputs, ... }:
# Requires nixpkgs with services.zapret2 (unstable / 26.11+).

{
  imports = [
    ./patch.nix
  ];
  services.zapret2 = {
    enable = true;
    package = inputs.nixpkgs-u.legacyPackages.${pkgs.stdenv.hostPlatform.system}.zapret2;

    extraOptions = [
      "--debug"
      # bundled with zapret2 itself, no need to keep a copy in ./files
      "--blob=quic_google:@${inputs.nixpkgs-u.legacyPackages.${pkgs.stdenv.hostPlatform.system}.zapret2}/share/zapret2/files/fake/quic_initial_www_google_com.bin"
    ];
  };
}
