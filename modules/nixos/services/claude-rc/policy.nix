{
  config,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) getExe mkIf;

  cfg = config.${namespace}.services.claude-rc;

  stateDir = "/var/lib/claude";
  repoDir = "${stateDir}/snowflake";
  nixCache = "${stateDir}/.cache/nix";

  withSecret = name: envVar: secret: command:
    pkgs.writeShellApplication {
      inherit name;
      text = ''
        ${envVar}="$(< ${config.age.secrets.${secret}.path})"
        export ${envVar}
        exec ${command}
      '';
    };

  settings = {
    permissions = {
      deny = [
        "Read(//run/agenix/**)"
        "Read(~/.claude/.credentials.json)"
        "Read(~/.claude.json)"
        "Edit(~/.claude/settings.json)"
        "Edit(~/.claude/settings.local.json)"
        "Edit(~/.claude.json)"
      ];
      blockReadsOutsideWorkingDirectories = true;
      blockWritesOutsideWorkingDirectories = true;
      disableBypassPermissionsMode = "disable";
    };

    disableAllHooks = true;

    allowAllClaudeAiMcps = true;
    deniedMcpServers = [
      {serverName = "claude.ai Hevy";}
      {serverName = "claude.ai Claude Docs";}
    ];

    sandbox = {
      enabled = true;
      failIfUnavailable = true;
      allowUnsandboxedCommands = false;
      excludedCommands = [];
      bwrapPath = getExe pkgs.bubblewrap;
      socatPath = getExe pkgs.socat;
      filesystem = {
        denyRead = ["~/" "/run/agenix"];
        allowRead = [repoDir nixCache];
        allowWrite = ["${repoDir}/.git" nixCache];
        allowManagedReadPathsOnly = true;
      };
      network = {
        allowAllUnixSockets = true;
        allowedDomains = [
          "github.com"
          "*.github.com"
          "*.githubusercontent.com"
          "codeberg.org"
          "cache.nixos.org"
          "channels.nixos.org"
        ];
        allowManagedDomainsOnly = true;
      };
    };
  };

  mcp.mcpServers = {
    github = {
      type = "stdio";
      command =
        getExe (withSecret "claude-rc-mcp-github" "GITHUB_PERSONAL_ACCESS_TOKEN" "claude-rc-github-token"
          "${getExe pkgs.github-mcp-server} stdio");
    };
    context7 = {
      type = "stdio";
      command =
        getExe (withSecret "claude-rc-mcp-context7" "CONTEXT7_API_KEY" "claude-rc-context7"
          (getExe pkgs.context7-mcp));
    };
    mcp-nixos = {
      type = "stdio";
      command = getExe pkgs.mcp-nixos;
    };
    caldav = {
      type = "stdio";
      command =
        getExe (withSecret "claude-rc-mcp-caldav" "CALDAV_PASSWORD" "claude-rc-caldav"
          (getExe pkgs.${namespace}.caldav-mcp));
      env = {
        CALDAV_URL = "http://127.0.0.1:${toString config.${namespace}.services.radicale.port}";
        CALDAV_USERNAME = "jervw";
        CALDAV_TIMEZONE = config.time.timeZone;
        CALDAV_ALLOW_TOOLS = "essential";
      };
    };
  };
in {
  config = mkIf cfg.enable {
    age.secrets = {
      claude-rc-github-token = {
        file = "${inputs.self}/secrets/claude-rc-github-token.age";
        owner = "claude";
        mode = "0400";
      };
      claude-rc-context7 = {
        file = "${inputs.self}/secrets/mcp-context7.age";
        owner = "claude";
        mode = "0400";
      };
      claude-rc-caldav = {
        file = "${inputs.self}/secrets/radicale-jervw.age";
        owner = "claude";
        mode = "0400";
      };
    };

    environment.etc = {
      "claude-code/managed-settings.json".text = builtins.toJSON settings;
      "claude-code/managed-mcp.json".text = builtins.toJSON mcp;
      "claude-code/CLAUDE.md".text =
        builtins.readFile ../../../home/programs/tools/claude-code/AGENTS.md
        + "\n"
        + builtins.readFile ./thor.md;
    };
  };
}
