{
  config,
  lib,
  ...
}: let
  cfg = config.ccg.self-hosting.workout-watch;
in {
  options.ccg.self-hosting.workout-watch.enable = lib.ccg.mkBoolOpt' false;

  config = lib.mkIf cfg.enable {
    services.workout-watch = {
      enable = true;
      # Its only user, as tailscale serve names them
      login = config.ccg.networking.gate.owner;
    };
    # Its SQLite file, copied with the server stopped. Under private/, as its user is dynamic
    ccg.backup.services.workout-watch.paths = ["/var/lib/private/workout-watch"];

    # https://<host>.<tailnet>:8095, the address the phone app is built with
    ccg.networking.gate.sites."8095".backend = "http://unix:${config.services.workout-watch.socket}:";
    # Its socket for nginx too: a group they share, its socket writable by it
    users.groups.workout-watch-socket = {};
    systemd.services.workout-watch.serviceConfig = {
      Group = "workout-watch-socket";
      RuntimeDirectoryMode = lib.mkForce "0750";
      UMask = lib.mkForce "0007";
    };
    systemd.services.nginx.serviceConfig.SupplementaryGroups = ["workout-watch-socket"];
  };
}
