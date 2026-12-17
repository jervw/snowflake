{
  lib,
  namespace,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  imports = [./hardware.nix];

  networking.firewall.interfaces.enp4s0 = {
    allowedUDPPorts = [53];
    allowedTCPPorts = [443];
  };

  nietos = {
    hardware = {
      cpu.intel = enabled;
      storage = {
        zfs = true;
        extra = true;
      };
    };
    networking = {
      static-ip = {
        enable = true;
        adapter = "enp4s0";
        ip = "10.0.0.3/26";
        gateway = "10.0.0.1";
        dns = ["9.9.9.9" "1.1.1.1"];
      };
      tailscale = {
        enable = true;
        extraUpFlags = [
          "--accept-dns=false"
          "--ssh"
        ];
      };
    };

    security = {
      hardening = enabled;
    };

    services = {
      beszel.agent.extraFilesystems = {
        "/mnt/extra" = "Extra";
        "/mnt/storage" = "Storage";
      };
      claude-rc = enabled;
      zennotes.mcp = {
        credentials.claude = {
          tokenSha256 = "5d8be6711da249e12322cdcb9c9e73bec97ab3e64a35b4cd91a006962d746a2a";
          access = "write";
        };
        tunnel.id = "16a963f1-ac5d-461f-a08f-11dffbb8e110";
      };
    };

    suites = {
      core = enabled;
      server = enabled;
    };

    system = {
      backup = {
        server = enabled;
        enable = true;
        paths = [
          "/home"
          "/var/lib"
          "/mnt/storage/Diat"
          "/mnt/storage/Immich-Library"
          "/mnt/storage/NAS"
          "/mnt/storage/ZenNotes"
        ];
        # Regenerable by Immich
        exclude = [
          "/mnt/storage/Immich-Library/encoded-video"
          "/mnt/storage/Immich-Library/thumbs"
        ];
        sqliteDirs = ["/var/lib"];
      };
      boot = enabled;
    };
  };

  system.stateVersion = "24.05";
}
