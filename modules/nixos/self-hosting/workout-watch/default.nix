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
    ccg.networking.tailscale.serve."8095" = "unix:${config.services.workout-watch.socket}";
  };
}
