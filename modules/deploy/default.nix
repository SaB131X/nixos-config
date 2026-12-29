# modules/deploy/default.nix
{ lib, config, pkgs, ... }:

{
  # here we declare options which we'll use in hosts
  options.deploy = {
    target-host.enable = lib.mkEnableOption "Target Host (Remote server that accepts the update)";
    build-host.enable = lib.mkEnableOption "Build Host (Machine that builds system, Self for now)";
  };
  
  config = lib.mkMerge [
    # Unconditional part
    {
      programs.ssh.startAgent = lib.mkDefault true;
      services.gnome.gcr-ssh-agent.enable = lib.mkDefault false;
    }
    # Target Host part (client, a machine that you update)
    (lib.mkIf config.deploy.target-host.enable {
      services.openssh = {
        enable = lib.mkForce true;
        settings = {
          PubkeyAuthentication = lib.mkForce true;
          AllowAgentForwarding = true;
        };
      };
      # Enable pam_rssh for sudo
      security.pam.services.sudo.rssh = true;
      networking.firewall = {
        enable = true;
        allowedTCPPorts = [ 22 ];
        allowedUDPPorts = [ 22 ];
      };
      users.users."sab131x" = {
        isNormalUser = true;
        description = "SaB131X";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILW22Iqsoc7j//F7iLEkQUWzOtGJZW65FmT/ASQSPxq6 sea1024wm@gmail.com"
        ];
      };
      nix.settings.trusted-users = [
        "root"
        "sab131x"
        "@wheel"
      ];
    })
    # Build Host part (server, a machine that builds the drv)
    (lib.mkIf config.deploy.build-host.enable {
    })
  ];
}