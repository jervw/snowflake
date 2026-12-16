{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) mkIf mkEnableOption mkOption types forEach optionals;
  # Snowfall's module wrapper only forwards named arguments, so `utils` is not passed in.
  inherit (config._module.args) utils;
  inherit (config.${namespace}) user;
  cfg = config.${namespace}.system.impermanence;
  greeter = config.services.greetd.settings.default_session.user;
  btrfsDeviceUnit = "${utils.escapeSystemdPath cfg.device}.device";

  mkDirs = prefix: dirs: forEach dirs (x: "${prefix}${x}");
in {
  options.${namespace}.system.impermanence = {
    enable = mkEnableOption "impermanence";
    device = mkOption {
      type = types.str;
      default = "/dev/mapper/nixos";
      description = "Btrfs device whose root subvolume is recreated on every boot.";
    };
    rootSubvolume = mkOption {
      type = types.str;
      default = "root";
      description = "Name of the top-level subvolume mounted at /.";
    };
    keepOldRootsDays = mkOption {
      type = types.ints.positive;
      default = 30;
      description = "Days to keep previous root subvolumes under old_roots before deleting them.";
    };
  };
  config = mkIf cfg.enable {
    # Secrets are decrypted in the initrd, before /etc/ssh is bind-mounted.
    age.identityPaths = ["/persist/etc/ssh/ssh_host_ed25519_key"];

    boot.initrd.systemd.services.wipe-root = {
      unitConfig.DefaultDependencies = false;
      serviceConfig.Type = "oneshot";
      wantedBy = ["initrd.target"];
      before = ["sysroot.mount"];
      requires = [btrfsDeviceUnit];
      after = [btrfsDeviceUnit "local-fs-pre.target"];

      script = ''
        mkdir -p /btrfs_tmp
        mount -o subvolid=5 ${cfg.device} /btrfs_tmp
        trap 'umount /btrfs_tmp' EXIT

        if [[ -e /btrfs_tmp/${cfg.rootSubvolume} ]]; then
          mkdir -p /btrfs_tmp/old_roots
          timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/${cfg.rootSubvolume})" "+%Y-%m-%d_%H:%M:%S")
          mv /btrfs_tmp/${cfg.rootSubvolume} "/btrfs_tmp/old_roots/$timestamp"
        fi

        cutoff=$(date --date="${toString cfg.keepOldRootsDays} days ago" +%s)
        for old in /btrfs_tmp/old_roots/*; do
          [[ -d $old ]] || continue
          if (( $(stat -c %Y "$old") < cutoff )); then
            btrfs subvolume delete --recursive "$old"
          fi
        done

        btrfs subvolume create /btrfs_tmp/${cfg.rootSubvolume}
      '';
    };

    environment.systemPackages = [
      (pkgs.${namespace}.persist-prune.override {keep = ["password"];})
    ];

    environment.persistence."/persist" = {
      hideMounts = true;
      allowTrash = true;
      directories =
        [
          "/tmp"
          "/var/db/sudo"
          "/var/lib/sbctl"
          "/var/log"
          "/var/tmp"
        ]
        ++ mkDirs "/etc/" ["NetworkManager" "nix" "ssh"]
        ++ mkDirs "/var/lib/" ["bluetooth" "docker" "libvirt" "nixos" "pipewire" "tailscale"]
        ++ mkDirs "/var/lib/systemd/" ["coredump" "timers"]
        ++ optionals config.services.greetd.enable [
          {
            directory = "/var/lib/noctalia-greeter";
            user = greeter;
            inherit (config.users.users.${greeter}) group;
            mode = "0750";
          }
          {
            directory = "/var/lib/AccountsService";
            mode = "0775";
          }
        ];
      files = ["/etc/machine-id"];

      users.${user.name} = {
        directories =
          [
            ".dots"
            ".steam" # For some reason this needs to be persisted when using Millenium
            "dev"
            "docs"
            "download"
            "games"
            "music"
            "other"
            "pics"
            "vids"
          ]
          ++ mkDirs ".cache/" ["inshellah" "nix" "noctalia" "rpcs3"]
          ++ mkDirs ".config/" [
            "celler"
            "cider"
            "claude"
            "faugus-launcher"
            "fluxercanary"
            "dconf"
            "fcitx5"
            "feishin"
            "gh"
            "github-copilot"
            "heroic"
            "librewolf"
            "mitos/spelling"
            "noctalia"
            "nushell"
            "millennium"
            "obs-studio"
            "Proton Mail"
            "qt6ct"
            "rclone"
            "rpcs3"
            "sh.cider.genten"
            "ZapZap"
            "ZenNotes"
            "zennotes"
            "uwsm"
          ]
          ++ mkDirs ".local/share/" [
            "Anki2"
            "atuin"
            "com.edde746.plezy"
            "PrismLauncher"
            "faugus-launcher"
            "mitos"
            "Steam"
            "direnv"
            "osu"
            "millennium"
            "serein"
            "fish"
            "umu"
            "voxtype"
            "ZapZap"
            "zellij"
          ]
          ++ mkDirs ".local/state/" ["syncthing" "wireplumber" "noctalia" "mitos" "yt-triage"]
          ++ [
            {
              directory = ".gnupg";
              mode = "0700";
            }
            {
              directory = ".local/share/keyrings";
              mode = "0700";
            }
            {
              directory = ".ssh";
              mode = "0700";
            }
          ];
      };
    };
    systemd.tmpfiles.rules = mkDirs "L /var/lib/NetworkManager/" [
      "secret_key - - - - /persist/var/lib/NetworkManager/secret_key"
      "seen-bssids - - - - /persist/var/lib/NetworkManager/seen-bssids"
      "timestamps - - - - /persist/var/lib/NetworkManager/timestamps"
    ];
  };
}
