{
  config,
  lib,
  ...
}: let
  cfg = config.ccg.networking.gate;

  socket = port: "/run/nginx/gate-${port}.sock";
  # The port of a backend on this machine, which only nginx may reach
  localPort = site: let
    port = builtins.match "http://127\\.0\\.0\\.1:([0-9]+).*" site.backend;
  in
    if port == null
    then null
    else lib.head port;
  localPorts = lib.filter (port: port != null) (map localPort (lib.attrValues cfg.sites));
  nginxOnly = map (port: "OUTPUT -o lo -d 127.0.0.1 -p tcp --dport ${port} -m owner ! --uid-owner nginx -j REJECT") localPorts;
  nginxOnly6 = map (port: "OUTPUT -o lo -d ::1 -p tcp --dport ${port} -m owner ! --uid-owner nginx -j REJECT") localPorts;
in {
  options.ccg.networking.gate = {
    # Put on the tailnet with HTTPS, by port, letting through only owner
    sites = lib.ccg.mkOpt' (lib.types.attrsOf lib.ccg.siteType) {};
    # The tailnet login of the only one let through
    owner = lib.mkOption {type = lib.types.str;};
  };

  # tailscale serve names the caller in Tailscale-User-Login, and only root, as
  # tailscaled, can open these sockets to set it
  config = lib.mkIf (cfg.sites != {}) {
    ccg.networking.tailscale.serve = lib.mapAttrs (port: _: "unix:${socket port}") cfg.sites;

    services.nginx = {
      enable = true;
      virtualHosts = lib.mapAttrs' (port: site:
        lib.nameValuePair "gate-${port}" {
          listen = [{addr = "unix:${socket port}";}];
          extraConfig = ''
            if ($http_tailscale_user_login != "${cfg.owner}") {
              return 403;
            }
            ${site.extraConfig}
          '';
          locations."/" = {
            proxyPass = site.backend;
            proxyWebsockets = site.websockets;
            # As tailscale serve sent them: nginx would add its own address, which a
            # socket doesn't have
            extraConfig = ''
              proxy_set_header Host $host:${port};
              proxy_set_header X-Forwarded-For $http_x_forwarded_for;
              proxy_set_header X-Forwarded-Proto https;
            '';
          };
        })
      cfg.sites;
    };

    networking.firewall = {
      extraCommands =
        lib.concatMapStrings (rule: "iptables -C ${rule} || iptables -A ${rule}\n") nginxOnly
        + lib.concatMapStrings (rule: "ip6tables -C ${rule} || ip6tables -A ${rule}\n") nginxOnly6;
      extraStopCommands =
        lib.concatMapStrings (rule: "iptables -D ${rule} || true\n") nginxOnly
        + lib.concatMapStrings (rule: "ip6tables -D ${rule} || true\n") nginxOnly6;
    };
  };
}
