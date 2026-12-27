{
  host,
  config,
  inputs,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ./disk-config.nix
  ];

  ccg.system.boot.efi.enable = true;
  # Builds aarch64 systems, such as Raspberry Pi images, under emulation
  boot.binfmt.emulatedSystems = ["aarch64-linux"];
  ccg.system.base.enable = true;

  ccg.hardware.battery.enable = true;
  ccg.notify.telegram = {
    enable = true;
    sopsFile = "${inputs.secrets}/secrets/telegram.yaml";
  };
  ccg.hardware.smartd = {
    enable = true;
    notifier = config.ccg.notify.telegram.notifier;
  };
  ccg.monitoring.health = {
    enable = true;
    notifier = config.ccg.notify.telegram.notifier;
  };

  ccg.users = config.ccg.usersCatalog.${host};
  ccg.openssh.enable = true;
  ccg.docker.enable = true;

  ccg.desktop.graphics.enable = true;
  ccg.hardware.nvidia.enable = true;
  ccg.system.print.enable = true;
  ccg.system.fonts.enable = true;
  ccg.networking.wifi.enable = true;
  ccg.networking.core = {
    hostname = host;
    enable = true;
  };

  ccg.games.factorio.enable = true;
  ccg.networking.surfshark.enable = false;
  ccg.networking.tailscale = {
    enable = true;
    withKey = true;
    # A German exit, and the home LAN from anywhere
    exitNode = true;
    routes = ["192.168.178.0/24"];
  };
  # Who may use what it serves on the tailnet: only its owner, on their own devices
  ccg.networking.gate.owner = "biondifilippo00@gmail.com";
  # DNS filtering for the tailnet and the home network
  ccg.networking.blocky.enable = true;
  # Watches server-casa, which watches this server
  ccg.monitoring.gatus = {
    enable = true;
    endpoints = [
      {
        name = "SSH";
        group = "server-casa";
        url = "ssh://server-casa.${config.ccg.networking.tailscale.tailnet}:22";
        conditions = ["[CONNECTED] == true"];
      }
    ];
  };
  ccg.self-hosting.immich.enable = true;
  ccg.self-hosting.home-assistant.enable = true;
  ccg.backup = {
    enable = true;
    notifier = config.ccg.notify.telegram.notifier;
  };
  ccg.self-hosting.interpelli-bot.enable = true;
  ccg.self-hosting.workout-watch.enable = true;
  ccg.self-hosting.yahtzee-bot.enable = true;
  ccg.self-hosting.gerrit = {
    enable = true;
    projects = {
      # Gerrit's own, inherited by all the others: only who is signed in reads
      # the code and the reviews, not Anonymous Users as by default
      All-Projects.settings."access.refs/heads/*".read = "group Registered Users";
      nix-config = {
        description = "nix-config, mirrored to GitHub";
        mirror = true;
      };
      chezmoi-config = {
        description = "chezmoi-config, mirrored to GitHub";
        mirror = true;
      };
      claude-plugins = {
        description = "Personal Claude Code plugin marketplace";
        mirror = true;
      };
      nvim-config = {
        description = "nvim-config, mirrored to GitHub";
        mirror = true;
      };
      workout-watch = {
        description = "Workout timer and log for Wear OS, mirrored to GitHub";
        mirror = true;
      };
      watch-buttons = {
        description = "Custom actions for the Galaxy Watch buttons, mirrored to GitHub";
        mirror = true;
      };
      yahtzee-bot = {
        description = "Telegram bot to play Yahtzee in group chats, mirrored to GitHub";
        mirror = true;
      };
      yacht-odds = {
        description = "The dice game Yacht with its odds and perfect play, as a web app; mirrored to GitHub";
        mirror = true;
      };
      vscode-gerrit-review = {
        description = "VS Code extension to review Gerrit changes, mirrored to GitHub";
        mirror = true;
      };
      interpelli-bot = {
        description = "Telegram bot for Argo interpelli, mirrored to GitHub";
        mirror = true;
      };
      schisma.description = "Real-time strategy game for LAN play";
    };
  };
  # ccg.self-hosting.proxmox.enable = true;

  ccg.apps.tools.nix-ld.enable = true;

  /*
  * DO NOT CHANGE THIS VALUE.
  * It is managed by NixOS.
  */
  system.stateVersion = "24.05";
}
