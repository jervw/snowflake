{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) boolToString concatStringsSep escapeShellArg getExe isBool isList makeBinPath mapAttrsToList mkEnableOption mkIf;
  inherit (config.${namespace}) user;

  cfg = config.${namespace}.services.claude-rc;

  stateDir = "/var/lib/claude";
  repoDir = "${stateDir}/snowflake";

  rcEnv = {
    HOME = stateDir;
    SHELL = "${pkgs.bashInteractive}/bin/bash";
    DISABLE_AUTOUPDATER = "1";
    XDG_CACHE_HOME = "${stateDir}/.cache";
    GIT_AUTHOR_NAME = user.fullName;
    GIT_COMMITTER_NAME = user.fullName;
    GIT_AUTHOR_EMAIL = user.email;
    GIT_COMMITTER_EMAIL = user.email;
  };

  rcPath = with pkgs; [bashInteractive coreutils findutils gnugrep gnused gawk diffutils git openssh nix systemd jq];

  rcProps = {
    User = "claude";
    Group = "claude";
    WorkingDirectory = repoDir;
    UMask = "0027";
    StateDirectory = "claude";
    StateDirectoryMode = "0710";
    ProtectHome = true;
    ProtectSystem = "strict";
    PrivateTmp = true;
    NoNewPrivileges = true;
    InaccessiblePaths = ["/mnt"];
    # The sandbox's bwrap needs user namespaces, mount syscalls and a fresh /proc mount, so
    # RestrictNamespaces, PrivateUsers, SystemCallFilter=@system-service, ProtectHostname,
    # ProtectKernelLogs and ProtectKernelTunables break it; MemoryDenyWriteExecute breaks Node's JIT.
    CapabilityBoundingSet = "";
    LockPersonality = true;
    PrivateDevices = true;
    ProtectClock = true;
    ProtectControlGroups = true;
    ProtectKernelModules = true;
    ProtectProc = "invisible";
    RestrictAddressFamilies = ["AF_UNIX" "AF_INET" "AF_INET6" "AF_NETLINK"];
    RestrictRealtime = true;
    RestrictSUIDSGID = true;
    SystemCallArchitectures = "native";
  };

  toProp = v:
    if isBool v
    then boolToString v
    else if isList v
    then concatStringsSep " " v
    else toString v;

  shell = pkgs.writeShellApplication {
    name = "claude-rc-shell";
    text = ''
      exec systemd-run --pty --wait --collect --quiet \
        ${concatStringsSep " " (mapAttrsToList (k: v: "-p ${escapeShellArg "${k}=${toProp v}"}") rcProps)} \
        ${concatStringsSep " " (mapAttrsToList (k: v: "-E ${escapeShellArg "${k}=${v}"}") rcEnv)} \
        -E PATH=${makeBinPath rcPath} \
        ${getExe pkgs.claude-code} "$@"
    '';
  };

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

    environment.systemPackages = [prepare shell];

    systemd.services.claude-rc = {
      description = "Claude Code Remote Control";
      wantedBy = ["multi-user.target"];
      wants = ["network-online.target"];
      after = ["network-online.target"];
      environment = rcEnv;
      path = rcPath;
      serviceConfig =
        rcProps
        // {
          ExecStartPre = getExe prepare;
          ExecStart = "${getExe pkgs.claude-code} remote-control --spawn=worktree --no-create-session-in-dir --name thor";
          Restart = "on-failure";
          RestartSec = 30;
        };
    };
  };
}
