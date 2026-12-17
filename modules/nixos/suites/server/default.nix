{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkDefault mkEnableOption mkIf;
  inherit (lib.${namespace}) enabled;

  cfg = config.${namespace}.suites.server;
in {
  options.${namespace}.suites.server = {
    enable = mkEnableOption "Server common services";
  };

  config = mkIf cfg.enable {
    ${namespace} = {
      services = {
        adguard = mkDefault enabled;
        beszel.hub = mkDefault enabled;
        bookorbit = mkDefault enabled;
        caddy = mkDefault enabled;
        celler = mkDefault enabled;
        dawarich = mkDefault enabled;
        discord-free-game-notifier = mkDefault enabled;
        flaresolverr = mkDefault enabled;
        glance = mkDefault enabled;
        immich = mkDefault enabled;
        seerr = mkDefault enabled;
        karakeep = mkDefault enabled;
        mealie = mkDefault enabled;
        mediarr = mkDefault enabled;
        navidrome = mkDefault enabled;
        nfs-server = mkDefault enabled;
        nixpkgs-webhook = mkDefault enabled;
        paperless = mkDefault enabled;
        pocket-id = mkDefault enabled;
        plex = mkDefault enabled;
        slskd = mkDefault enabled;
        sparkyfitness = mkDefault enabled;
        qbittorrent = mkDefault enabled;
        radicale = mkDefault enabled;
        tautulli = mkDefault enabled;
        tinyauth = mkDefault enabled;
        wallos = mkDefault enabled;
        zennotes = mkDefault enabled;
      };
    };
  };
}
