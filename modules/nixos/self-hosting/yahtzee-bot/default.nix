{
  inputs,
  config,
  lib,
  ...
}: let
  cfg = config.ccg.self-hosting.yahtzee-bot;
in {
  options.ccg.self-hosting.yahtzee-bot.enable = lib.ccg.mkBoolOpt' false;

  config = lib.mkIf cfg.enable {
    services.yahtzee-bot = {
      enable = true;
      environmentFile = config.sops.secrets."yahtzee-bot-env".path;
    };
    # The games in play and the players' records, in a SQLite file copied with the bot stopped.
    # Under private/, as its user is dynamic
    ccg.backup.services.yahtzee-bot.paths = ["/var/lib/private/yahtzee-bot"];

    # TELEGRAM_BOT_TOKEN=..., the bot's token from @BotFather
    sops.secrets."yahtzee-bot-env".sopsFile = "${inputs.secrets}/secrets/yahtzee-bot.yaml";
  };
}
