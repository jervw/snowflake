{
  config,
  inputs,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption;
  cfg = config.${namespace}.services.radicale;
in {
  options.${namespace}.services.radicale = {
    enable = mkEnableOption "Radicale CalDAV server";
    host = mkOption {
      type = lib.types.str;
      default = "cal.jervw.dev";
      description = "Reverse proxy host name for the Radicale service";
    };
    port = mkOption {
      type = lib.types.port;
      default = 5232;
    };
  };

  config = mkIf cfg.enable {
    age.secrets.radicale-htpasswd = {
      file = "${inputs.self}/secrets/radicale-htpasswd.age";
      owner = "radicale";
      mode = "0400";
    };

    services = {
      radicale = {
        enable = true;
        settings = {
          server.hosts = ["127.0.0.1:${toString cfg.port}"];
          auth = {
            type = "htpasswd";
            htpasswd_filename = config.age.secrets.radicale-htpasswd.path;
            htpasswd_encryption = "bcrypt";
          };
          storage.filesystem_folder = "/var/lib/radicale/collections";
        };
      };

      caddy.virtualHosts."${cfg.host}".extraConfig = ''
        reverse_proxy http://127.0.0.1:${toString cfg.port}
        import cloudflare
      '';
    };
  };
}
