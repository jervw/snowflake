{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.${namespace}.services.claude-rc;

  stateDir = "/var/lib/claude";
  repoDir = "${stateDir}/snowflake";

  prepare = pkgs.writeShellApplication {
    name = "claude-rc-prepare";
    runtimeInputs = [pkgs.git];
    text = ''
      if [ ! -d ${repoDir}/.git ]; then
        git clone https://codeberg.org/jervw/snowflake.git ${repoDir}
      fi
      git -C ${repoDir} fetch origin
      git -C ${repoDir} checkout --detach origin/main
    '';
  };
in {
  imports = [./policy.nix ./push.nix];

  options.${namespace}.services.claude-rc = {
    enable = mkEnableOption "Claude Code Remote Control";
  };

  config = mkIf cfg.enable {
    users = {
      users.claude = {
        isSystemUser = true;
        group = "claude";
        home = stateDir;
        shell = pkgs.bashInteractive;
        extraGroups = ["systemd-journal"];
      };
      groups.claude = {};
    };

    nix.settings.allowed-users = ["claude"];

    systemd.tmpfiles.settings.claude-rc = let
      dir = mode: {
        d = {
          user = "claude";
          group = "claude";
          inherit mode;
        };
      };
    in {
      ${stateDir} = dir "0710";
      ${repoDir} = dir "0750";
      "${stateDir}/.cache" = dir "0700";
      "${stateDir}/.cache/nix" = dir "0700";
    };

    environment.systemPackages = [prepare];
  };
}
