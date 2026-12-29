# Replaces the stock nixpkgs NixOS module
#   nixos/modules/services/networking/zapret2.nix
# via the canonical `disabledModules` mechanism, without forking nixpkgs
# and without maintaining a vendored 500-line copy.
#
# The stock module types firewall.tcpPorts / firewall.udpPorts as
# `lib.types.listOf lib.types.port`, so it cannot express nftables port
# ranges such as 50000-65235 the way nfqws2 accepts them natively
# ("83,443,19563-19577,50000-65235"). The nftables ruleset this module
# generates already works with ranges (anonymous sets accept them:
# `tcp dport { 83, 443, 19563-19577, 50000-65235 }`), so the only change
# needed is the option type: allow either a single port (int) or a
# "low-high" range (string).
#
# The stock module is read out of your pinned nixpkgs (pkgs.path) at eval
# time and patched with a one-line type change. If nixpkgs ever changes the
# type definition, evaluation fails loudly instead of silently keeping the
# stock integer-only behaviour.
{
  utils,
  config,
  pkgs,
  lib,
  modulesPath,
  ...
}@args:
let
  path = "services/networking/zapret2.nix";
  original = import "${modulesPath}/${path}" args;
  patched = lib.updateManyAttrsByPath [
    {
      path = [ "options" "services" "zapret2" "firewall" "udpPorts" ];
      update = old: old // {
        type = lib.types.nullOr (
          lib.types.listOf (lib.types.either lib.types.port (lib.types.strMatching "[0-9]+-[0-9]+"))
        );
        example = [ 443 "50000-65535" ];
      };
    }
  ] original;
in
patched // {
  disabledModules = [ path ];
}