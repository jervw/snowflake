{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.programs.tools.claude-code;
  configDir = "${config.xdg.configHome}/claude";

  statusLine = pkgs.writeShellApplication {
    name = "claude-statusline";
    runtimeInputs = [pkgs.jq];
    text = ''
      jq -r '
        def pct: if . == null then null else round end;
        def color($p):
          if $p >= 90 then "\u001b[31m"
          elif $p >= 75 then "\u001b[33m"
          elif $p >= 50 then "\u001b[93m"
          else "\u001b[32m" end;
        def limit($label; $v):
          ($v | pct) as $p
          | if $p == null then empty
            else "\($label) \(color($p))\($p)%\u001b[0m" end;

        [
          "\u001b[1m\(.model.display_name)\u001b[0m",
          (.effort.level // empty | "\u001b[35m\(.)\u001b[0m"),
          (.context_window.used_percentage | pct | if . == null then empty else "ctx \(.)%" end),
          limit("5h"; .rate_limits.five_hour.used_percentage),
          limit("7d"; .rate_limits.seven_day.used_percentage)
        ] | join(" \u001b[2m│\u001b[0m ")
      '
    '';
  };
in {
  options.${namespace}.programs.tools.claude-code = {
    enable = lib.mkEnableOption "Enable Claude Code";
  };

  config = mkIf cfg.enable {
    ${namespace}.programs.tools.mcp.enable = true;

    programs.claude-code = {
      enable = true;
      enableMcpIntegration = true;
      # Claude Code writes to settings.json, e.g. when changing the model with /model.
      mutableSettings = true;
      context = ../AGENTS.md;
      inherit configDir;
      settings = {
        model = "opus";
        advisorModel = "opus";
        spinnerTipsEnabled = false;

        statusLine = {
          type = "command";
          command = lib.getExe statusLine;
          padding = 0;
        };

        attribution = {
          commit = "";
          pr = "";
        };

        # Keep secrets out of the Read tool. Allow rules are left to the TUI,
        # since the activation merge would overwrite arrays written at runtime.
        permissions.deny = [
          "Read(~/.ssh/**)"
          "Read(~/.gnupg/**)"
          "Read(~/.local/state/agenix/**)"
          "Read(//run/user/*/agenix/**)"
          "Read(//run/agenix/**)"
        ];
      };
    };
  };
}
