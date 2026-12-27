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
{ config, lib, pkgs, inputs, hostSystem, ... }:

let
  # Expects that zapret2 exists in pkgs (in fact it does on Nixos 26.11/27.05 [Unstable])
  # I used nixpkgs-u (unstable branch) here to get newest options anyway
  nixpkgsPath = inputs.nixpkgs-u.outPath;
  stockModuleFile = builtins.readFile "${nixpkgsPath}/nixos/modules/services/networking/zapret2.nix";

  stockType = "type = lib.types.nullOr (lib.types.listOf lib.types.port);";
  patchedType = "type = lib.types.nullOr (lib.types.listOf (lib.types.either lib.types.port (lib.types.strMatching \"[0-9]+-[0-9]+\")));";

  patchedText =
    assert lib.hasInfix stockType stockModuleFile;
    builtins.replaceStrings
      [
        stockType
        # The stock module declares its documentation next to itself
        # (`doc = ./zapret2.md;`). That file does not exist in the patched
        # copy created below, so the reference is dropped.
        "    doc = ./zapret2.md;\n"
      ]
      [
        patchedType
        ""
      ]
      stockModuleFile;
  patchedModulePath =
    let
      path = builtins.toFile "zapret2.nix" patchedText;
    in
    builtins.seq (builtins.readFile path) path;
in
{
  disabledModules = [ "services/networking/zapret2.nix" ];

  imports = [
    patchedModulePath
  ];
}