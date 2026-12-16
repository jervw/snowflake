{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption;
  cfg = config.${namespace}.services.mealie;
in {
  options.${namespace}.services.mealie = {
    enable = mkEnableOption "Mealie service";
    host = mkOption {
      type = lib.types.str;
      default = "recipes.jervw.dev";
      description = "Reverse proxy host name for the Mealie service";
    };
    port = mkOption {
      type = lib.types.port;
      default = 9000;
    };
  };

  config = mkIf cfg.enable {
    services = {
      mealie = {
        enable = true;
        inherit (cfg) port;
        listenAddress = "127.0.0.1";
        settings = {
          BASE_URL = "https://${cfg.host}";
          TZ = config.time.timeZone;
          ALLOW_SIGNUP = false;
        };
      };

      caddy.virtualHosts."${cfg.host}".extraConfig = ''
        reverse_proxy http://127.0.0.1:${toString cfg.port}
        import cloudflare
      '';
    };
  };
}
