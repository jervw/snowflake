{
  lib,
  namespace,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  imports = [
    ./hardware.nix
  ];

  nietos = {
    hardware = {
      airpods = enabled;
      cpu.intel = enabled;
      video.intel = enabled;
    };
    networking = {
      nfs = enabled;
      # Laptop roams; keep SSH Tailscale-only.
      ssh.lanSubnets = [];
      tailscale = enabled;
    };

    security = {
      hardening = enabled;
      yubikey = enabled;
    };

    suites = {
      core = enabled;
      desktop = enabled;
    };

    system = {
      backup = {
        enable = true;
        paths = [
          "/persist/etc"
          "/persist/home"
          "/persist/password"
          "/persist/var/lib/bluetooth"
          "/persist/var/lib/nixos"
          "/persist/var/lib/tailscale"
        ];
      };
      boot = {
        enable = true;
        plymouth = true;
        silentBoot = true;
      };
      impermanence = {
        enable = true;
        rootSubvolume = "@root";
        keepOldRootsDays = 7;
      };
    };
  };

  programs.nh.clean = {
    dates = "daily";
    extraArgs = "--keep-since 1d --keep 2";
  };

  nix.settings.keep-outputs = false;

  services = {
    journald.settings.Journal.SystemMaxUse = "200M";
    speechd.enable = false;
  };

  system.stateVersion = "24.05";
}
