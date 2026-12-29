# modules/network/zapret2/profiles/home.nix
{ lib, config, pkgs, inputs, ... }:

{
  imports = [
    ../default.nix
  ];
  services.zapret2 = {
    profiles = {
      tls-discord.priority = 150;
      tls.priority = 200;
      quic.priority = 400;
      discord-stun.priority = 500;
      wireguard.priority = 600;
    };
    # 1 Discord TLS
    profiles.tls-discord = {
      parameters = [
        "--filter-tcp=443"
        "--filter-l7=tls"
        "--hostlist=${../files/list-discord.txt}"
        "--hostlist-exclude=${../files/list-exceptions.txt}"
        "--out-range=-d10"
        "--payload=tls_client_hello"
        "--lua-desync=tcpseg:pos=0,midsld:ip_id=rnd:repeats=1" # (works now)
      ];
    };
    # 2 General TLS (Youtube + autolist)
    profiles.tls = {
      hosts.autodetect = {
        # Linux replacement for --hostlist-auto: zapret2 appends learned
        # hosts to this file at runtime (persisted in /var/lib/zapret2).
        enable = true;
        file = "/var/lib/zapret2/list-auto.txt";
      };
      parameters = [
        "--filter-tcp=443"
        "--filter-l7=tls"
        "--hostlist=${../files/list-youtube.txt}"
        "--hostlist-exclude=${../files/list-exceptions.txt}"
        "--out-range=-d10"
        "--payload=tls_client_hello"
        "--lua-desync=multidisorder:pos=2,midsld:seqovl=1"
      ];
    };
    # 3 QUIC General
    profiles.quic.parameters = [
      "--filter-udp=443"
      "--filter-l7=quic"
      "--hostlist=${../files/list-youtube.txt}"
      "--hostlist=${../files/list-discord.txt}"
      "--hostlist-exclude=${../files/list-exceptions.txt}"
      "--payload=quic_initial"
      "--lua-desync=fake:blob=fake_default_quic:repeats=2"
    ];
    # 4 Discord VC Traffic
    profiles.discord-stun.parameters = [
      "--filter-udp=19294-19344,50000-65535"
      "--filter-l7=discord,stun"
      "--payload=discord_ip_discovery,stun"
      "--lua-desync=fake:blob=fake_default_quic:repeats=5"
    ];
    # 5 Wireguard Tweaks
    profiles.wireguard.parameters = [
      "--filter-l7=wireguard,discord"
      "--hostlist-exclude=${../files/list-exceptions.txt}"
      "--payload=wireguard_initiation,wireguard_cookie,discord_ip_discovery"
      "--lua-desync=fake:blob=0x00000000000000000000000000000000:repeats=2"
    ];
    # Rerouted ports [not listed ports are ignored by nfqws2]
    firewall = {
      tcpPorts = [ 443 ];
      udpPorts = [ 443 "19294-19344" "50000-65535" ];
    };
  };
}