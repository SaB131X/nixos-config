# modules/desktopEnv/shared/rdp.nix
{ lib, config, pkgs, ... }:

{
  options.desktopEnv = {
    rdp-server = {
      enable = lib.mkEnableOption "KRDP server";
      ports = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [ 3389 ];
        example = [ 80 443 ];
        description = ''
          A list of RDP server ports that are opened on firewall level. 
          Not setting that option means that UDP and TCP ports 3389
          (default KRDP ports) will be opened.
        '';
      };
    };
    rdp-client.enable = lib.mkEnableOption "RDP client";
  };
  
  config = lib.mkMerge [
    # RDP Server
    (lib.mkIf config.desktopEnv.rdp-server.enable {
      networking.firewall = {
        enable = true;
        allowedTCPPorts = config.desktopEnv.rdp-server.ports;
        allowedUDPPorts = config.desktopEnv.rdp-server.ports;
      };
      environment.systemPackages = [ pkgs.kdePackages.krdp ];
    })
    # RDP Client
    (lib.mkIf config.desktopEnv.rdp-client.enable {
      environment.systemPackages = [ pkgs.freerdp ];
    })
  ];
}