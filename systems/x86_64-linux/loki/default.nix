{
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  imports = [./hardware.nix];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Secrets are decrypted in the initrd, before /etc/ssh is bind-mounted.
  age.identityPaths = ["/persist/etc/ssh/ssh_host_ed25519_key"];

  nietos = {
    hardware = {
      airpods = enabled;
      cpu.amd = enabled;
      headsetcontrol = enabled;
      logitech-mx-master-3s = enabled;
      video = {
        nvidia = {
          enable = true;
          enableCudaSupport = true;
        };
        i2c = enabled;
      };
      storage.extra = true;
      qmk = enabled;
      sony-inzone-h9-ii = enabled;
    };
    networking = {
      nfs = enabled;
      tailscale = enabled;
    };

    security = {
      hardening = enabled;
      yubikey = enabled;
    };

    suites = {
      core = enabled;
      desktop = enabled;
      gaming = enabled;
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
          "/persist/var/lib/sbctl"
          "/persist/var/lib/tailscale"
        ];
        exclude = [
          "Steam"
          "games"
        ];
      };
      boot = {
        enable = true;
        loader = "limine";
        plymouth = true;
        secureBoot = true;
        silentBoot = true;
        windowsEsp = "475ae918-2e98-423f-96ce-e7a7d2b1752a";
      };
      impermanence = enabled;
    };

    virtualisation = {
      docker = enabled;
      qemu = enabled;
    };
  };

  system.stateVersion = "24.05";
}
