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

  repoDir = "/var/lib/claude/snowflake";
  bareDir = "/var/lib/claude-push/snowflake.git";

  push = pkgs.writeShellApplication {
    name = "claude-push";
    runtimeInputs = [pkgs.git pkgs.openssh];
    text = ''
      b="$1"
      if ! git check-ref-format --branch "$b" >/dev/null; then
        echo "invalid branch name: $b" >&2
        exit 64
      fi

      [ -d ${bareDir} ] || git init --quiet --bare ${bareDir}

      # Fetching into a bare repo we own keeps the claude-owned clone's
      # config, hooks and fsmonitor out of the push.
      git -C ${bareDir} -c protocol.file.allow=always -c safe.directory=${repoDir} \
        fetch --no-tags ${repoDir} "+refs/heads/$b:refs/heads/$b"

      for url in git@codeberg.org:jervw/snowflake.git git@github.com:jervw/snowflake.git; do
        git -C ${bareDir} push "$url" "refs/heads/$b:refs/heads/$b"
      done
    '';
  };
in {
  config = mkIf cfg.enable {
    users = {
      users.claude-push = {
        isSystemUser = true;
        group = "claude-push";
        home = "/var/lib/claude-push";
        extraGroups = ["claude"];
      };
      groups.claude-push = {};
    };

    age.secrets.claude-rc-ssh-key = {
      file = "${inputs.self}/secrets/claude-rc-ssh-key.age";
      owner = "claude-push";
      mode = "0400";
    };

    programs.ssh.knownHosts = {
      "github.com".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      "codeberg.org".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIVIC02vnjFyL+I4RHfvIGNtOgJMe769VTF1VR4EB3ZB";
    };

    systemd.services."claude-push@" = {
      description = "Push branch %I of the Claude Remote Control clone";
      environment = {
        GIT_SSH_COMMAND = "ssh -i ${config.age.secrets.claude-rc-ssh-key.path} -o IdentitiesOnly=yes -o BatchMode=yes";
        GIT_CONFIG_GLOBAL = "/dev/null";
      };
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${getExe push} %I";
        User = "claude-push";
        Group = "claude-push";
        StateDirectory = "claude-push";
        StateDirectoryMode = "0700";
        ProtectHome = true;
        ProtectSystem = "strict";
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id == "org.freedesktop.systemd1.manage-units" &&
              subject.user == "claude" &&
              action.lookup("verb") == "start" &&
              /^claude-push@.+\.service$/.test(action.lookup("unit"))) {
            return polkit.Result.YES;
          }
        });
      '';
    };
  };
}
