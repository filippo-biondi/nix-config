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
      login = "biondifilippo00@gmail.com";
    };
    # Its SQLite file, copied with the server stopped. Under private/, as its user is dynamic
    ccg.backup.services.workout-watch.paths = ["/var/lib/private/workout-watch"];

    # https://<host>.<tailnet>:8095, the address the phone app is built with
    systemd.services.workout-watch-tailscale-serve = {
      after = ["tailscaled.service" "workout-watch.service"];
      wants = ["tailscaled.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        Restart = "on-failure";
        RestartSec = 10;
      };
      script = "${config.services.tailscale.package}/bin/tailscale serve --bg --https=8095 unix:${config.services.workout-watch.socket}";
    };
  };
}
