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
          "/home"
          "/var/lib"
        ];
      };
      boot = {
        enable = true;
        plymouth = true;
        silentBoot = true;
      };
    };
  };

  programs.nh.clean = {
    dates = "daily";
    extraArgs = "--keep-since 1d --keep 2";
  };

  nix.settings.keep-outputs = false;

  system.stateVersion = "24.05";
}
