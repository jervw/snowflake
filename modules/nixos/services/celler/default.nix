{
  config,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption;

  cfg = config.${namespace}.services.celler;
in {
  options.${namespace}.services.celler = {
    enable = mkEnableOption "Celler Nix binary cache";

    host = mkOption {
      type = lib.types.str;
      default = "cache.jervw.dev";
      description = "Public host name for the Celler cache";
    };

    port = mkOption {
      type = lib.types.port;
      default = 3904;
      description = "Local Celler HTTP port";
    };

    retentionPeriod = mkOption {
      type = lib.types.str;
      default = "1 month";
      description = "Time unused cache objects are retained before garbage collection";
    };
  };

  config = mkIf cfg.enable {
    services = {
      cellerd = {
        enable = true;
        package = inputs.celler.packages.${pkgs.stdenv.hostPlatform.system}.celler;

        settings = {
          listen = "127.0.0.1:${toString cfg.port}";
          allowed-hosts = [cfg.host];
          api-endpoint = "https://${cfg.host}/";
          require-proof-of-possession = true;

          database.url = "sqlite:///var/lib/cellerd/server.db?mode=rwc";

          storage = {
            type = "local";
            path = "/var/lib/cellerd/storage";
          };

          compression.type = "zstd";

          garbage-collection = {
            interval = "12 hours";
            default-retention-period = cfg.retentionPeriod;
          };

          jwt.rs256-public-key-file = ./public-key.pem;
        };
      };

      caddy.virtualHosts."${cfg.host}".extraConfig = ''
        reverse_proxy http://127.0.0.1:${toString cfg.port}
        import cloudflare
      '';
    };

    # DynamicUser keeps the real StateDirectory here; restic stores /var/lib/cellerd as a symlink.
    ${namespace}.system.backup.exclude = ["/var/lib/private/cellerd/storage"];
  };
}
