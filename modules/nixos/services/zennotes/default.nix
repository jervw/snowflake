{
  config,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) filterAttrs mapAttrsToList mkEnableOption mkIf mkOption optionalAttrs types;

  cfg = config.${namespace}.services.zennotes;

  mcpCredentials = pkgs.writeText "zennotes-mcp-credentials.json" (builtins.toJSON {
    version = 1;
    credentials = mapAttrsToList (name: c:
      {
        inherit name;
        inherit (c) tokenSha256 access;
      }
      // filterAttrs (_: v: v != []) {inherit (c) allow deny;})
    cfg.mcp.credentials;
  });
in {
  options.${namespace}.services.zennotes = {
    enable = mkEnableOption "ZenNotes server";

    host = mkOption {
      type = types.str;
      default = "notes.jervw.dev";
      description = "Reverse proxy host name for the web app and API";
    };

    port = mkOption {
      type = types.port;
      default = 7880;
    };

    vaultPath = mkOption {
      type = types.path;
      default = "/mnt/storage/ZenNotes";
    };

    mcp = {
      credentials = mkOption {
        type = types.attrsOf (types.submodule {
          options = {
            tokenSha256 = mkOption {
              type = types.strMatching "[0-9a-f]{64}";
              description = "SHA-256 of the bearer token (`printf %s \"$TOKEN\" | sha256sum`)";
            };
            access = mkOption {
              type = types.enum ["read" "comment" "write"];
            };
            allow = mkOption {
              type = types.listOf types.str;
              default = [];
              description = "Folders and notes to share; empty shares the whole vault";
            };
            deny = mkOption {
              type = types.listOf types.str;
              default = [];
              description = "Folders and notes to hide, even inside an allowed one";
            };
          };
        });
        default = {};
        description = "MCP credentials served at /mcp, keyed by name";
      };

      tunnel = {
        id = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Cloudflare Tunnel UUID that publishes /mcp; null keeps it tailnet-only";
        };
        host = mkOption {
          type = types.str;
          default = "notes-mcp.jervw.dev";
          description = "Public host name routed through the tunnel";
        };
      };
    };
  };

  config = mkIf cfg.enable {
    users = {
      users.zennotes = {
        isSystemUser = true;
        group = "zennotes";
      };
      groups.zennotes = {};
    };

    systemd.tmpfiles.settings.zennotes.${cfg.vaultPath}.d = {
      user = "zennotes";
      group = "zennotes";
      mode = "0700";
    };

    age.secrets =
      {
        zennotes-auth-token.file = "${inputs.self}/secrets/zennotes-auth-token.age";
      }
      // optionalAttrs (cfg.mcp.tunnel.id != null) {
        cloudflared-zennotes.file = "${inputs.self}/secrets/cloudflared-zennotes.age";
      };

    systemd.services.zennotes = {
      description = "ZenNotes server";
      wantedBy = ["multi-user.target"];
      after = ["network.target"];

      environment =
        {
          ZENNOTES_BIND = "127.0.0.1:${toString cfg.port}";
          ZENNOTES_VAULT_PATH = cfg.vaultPath;
          ZENNOTES_CONFIG_PATH = "/var/lib/zennotes/server.json";
          ZENNOTES_AUTH_TOKEN_FILE = "%d/auth-token";
          ZENNOTES_PERSIST_SESSIONS = "1";
          ZENNOTES_BEHIND_TLS = "1";
        }
        // optionalAttrs (cfg.mcp.credentials != {}) {
          ZENNOTES_MCP_ENABLED = "1";
          ZENNOTES_MCP_CREDENTIALS_FILE = "${mcpCredentials}";
        };

      serviceConfig = {
        ExecStart = lib.getExe pkgs.${namespace}.znserver;
        User = "zennotes";
        Group = "zennotes";
        LoadCredential = ["auth-token:${config.age.secrets.zennotes-auth-token.path}"];
        StateDirectory = "zennotes";
        StateDirectoryMode = "0700";
        ReadWritePaths = [cfg.vaultPath];
        Restart = "on-failure";

        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RestrictAddressFamilies = ["AF_INET" "AF_INET6" "AF_UNIX"];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = ["@system-service" "~@privileged" "~@resources"];
        UMask = "0077";
      };
    };

    services.caddy.virtualHosts."${cfg.host}".extraConfig = ''
      reverse_proxy http://127.0.0.1:${toString cfg.port}
      import cloudflare
    '';

    services.cloudflared = mkIf (cfg.mcp.tunnel.id != null) {
      enable = true;
      tunnels.${cfg.mcp.tunnel.id} = {
        credentialsFile = config.age.secrets.cloudflared-zennotes.path;
        ingress.${cfg.mcp.tunnel.host} = {
          service = "http://127.0.0.1:${toString cfg.port}";
          path = "^/mcp(/|$)";
        };
        default = "http_status:404";
      };
    };
  };
}
