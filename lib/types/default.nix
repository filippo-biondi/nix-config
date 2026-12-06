{lib, ...}: {
  userType = lib.types.submodule (
    {
      config,
      pkgs,
      ...
    }: {
      options = {
        username = lib.mkOption {
          type = lib.types.str;
          description = "The login username";
        };
        fullName = lib.mkOption {
          type = lib.types.str;
        };
        email = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
        sshKeys = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [];
        };
        shell = lib.mkOption {
          type = lib.types.package;
          default = pkgs.bash;
        };
        extraGroups = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [];
        };
        setPassword = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        linger = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
      };

      config = {
        fullName = lib.mkDefault config.username;
      };
    }
  );

  # Something that delivers a message to you, such as
  # config.ccg.notify.telegram.notifier, passed to what has things to report
  notifierType = lib.types.submodule {
    options.send = lib.mkOption {
      type = lib.types.path;
      description = "A program, run as root and with nothing on PATH: send <text>";
    };
  };

  # A website put on the tailnet behind the gate, config.ccg.networking.gate
  siteType = lib.types.submodule {
    options = {
      # What answers there, as nginx proxy_pass takes it: http://127.0.0.1:8080, or
      # http://unix:/run/app/socket: for a socket nginx may open
      backend = lib.mkOption {type = lib.types.str;};
      websockets = lib.ccg.mkBoolOpt' false;
      # More of nginx's settings for it, such as a larger body size
      extraConfig = lib.ccg.mkOpt' lib.types.lines "";
    };
  };
}
