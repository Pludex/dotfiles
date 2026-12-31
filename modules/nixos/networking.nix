{ meta, lib, ... }:
let
  inherit (meta) isContainer;
  dnsServers4 = [
    "1.1.1.1"
    "8.8.8.8"
  ];
  dnsServers6 = [
    "2606:4700:4700::1111"
    "2001:4860:4860::8888"
  ];
  dnsServers = dnsServers4 ++ dnsServers6;
  set4 = lib.concatStringsSep ", " ([ "127.0.0.0/8" ] ++ dnsServers4);
  set6 = lib.concatStringsSep ", " ([ "::1" ] ++ dnsServers6);
in
{
  networking = lib.mkMerge [
    { hostName = meta.name; }

    (lib.mkIf (!isContainer) {
      firewall = {
        enable = true;
        allowedTCPPorts = [
          22
          80
          443
        ];
        allowedUDPPorts = [ 51820 ];
      };

      nftables = {
        enable = true;
        flushRuleset = false;

        tables.dns-force4 = {
          family = "ip";
          content = ''
            chain output {
              type nat hook output priority -100; policy accept;
              ip daddr { ${set4} } accept
              udp dport 53 dnat to 1.1.1.1:53
              tcp dport 53 dnat to 1.1.1.1:53
            }
          '';
        };

        tables.dns-force6 = {
          family = "ip6";
          content = ''
            chain output {
              type nat hook output priority -100; policy accept;
              ip6 daddr { ${set6} } accept
              udp dport 53 dnat to [2606:4700:4700::1111]:53
              tcp dport 53 dnat to [2606:4700:4700::1111]:53
            }
          '';
        };

        tables.dns-block-dot = {
          family = "inet";
          content = ''
            chain output {
              type filter hook output priority 0; policy accept;
              ip daddr { ${lib.concatStringsSep ", " dnsServers4} } tcp dport 853 accept
              ip daddr { ${lib.concatStringsSep ", " dnsServers4} } udp dport 853 accept
              ip6 daddr { ${lib.concatStringsSep ", " dnsServers6} } tcp dport 853 accept
              ip6 daddr { ${lib.concatStringsSep ", " dnsServers6} } udp dport 853 accept
              tcp dport 853 reject
              udp dport 853 reject
            }
          '';
        };
      };

      networkmanager = {
        enable = true;
        dns = "systemd-resolved";
        wifi.backend = "iwd";
        connectionConfig = {
          "ipv4.ignore-auto-dns" = true;
          "ipv6.ignore-auto-dns" = true;
        };
      };

      wireless.enable = false;
    })

    (lib.mkIf isContainer {
      useDHCP = false;
      firewall.enable = false;
      nftables.enable = false;
      networkmanager.enable = false;
      resolvconf.enable = false;
    })
  ];

  services.resolved = lib.mkIf (!isContainer) {
    enable = true;
    settings.Resolve = {
      DNS = dnsServers;
      FallbackDNS = [ ];
      DNSOverTLS = "yes";
      DNSSEC = "allow-downgrade";
      Domains = [ "~." ];
    };
  };

  environment.persistence."/persist" = lib.mkIf (!isContainer) {
    directories = [
      "/var/lib/iwd"
      "/etc/NetworkManager/system-connections"
    ];
  };
}
