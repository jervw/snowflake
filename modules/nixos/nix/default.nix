{
  lib,
  config,
  inputs,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkDefault mkForce;
  inherit (config.${namespace}) user;
in {
  config = {
    age.secrets.nix-access-tokens = {
      file = "${inputs.self}/secrets/nix-access-tokens.age";
      mode = "0400";
      owner = user.name;
    };

    environment.systemPackages = [
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.celler.packages.${pkgs.stdenv.hostPlatform.system}.celler
    ];

    programs = {
      nh = {
        enable = true;
        flake = "/home/${user.name}/.dots";
        clean = {
          enable = true;
          extraArgs = mkDefault "--keep-since 1d --keep 3";
        };
      };
      nix-index-database.comma.enable = true;
    };

    documentation = {
      doc.enable = false;
      info.enable = false;

      man.cache.enable = mkForce false;
    };

    nix = {
      channel.enable = false;
      extraOptions = ''
        !include ${config.age.secrets.nix-access-tokens.path}
      '';
      settings = {
        extra-experimental-features = ["flakes" "nix-command"];
        warn-dirty = false;
        keep-going = true;
        keep-outputs = mkDefault true;
        auto-optimise-store = true;
        min-free = 8 * 1024 * 1024 * 1024;
        max-free = 20 * 1024 * 1024 * 1024;
        allowed-users = ["@wheel"];
        trusted-users = ["root" "@wheel"];
        accept-flake-config = true;
        connect-timeout = 5;
        substituters = [
          "https://cache.nixos.org"
          "https://nix-community.cachix.org"
          "https://cache.soopy.moe" # Linux T2
          "https://noctalia.cachix.org"
          "https://cache.nixos-cuda.org"
          "https://cache.jervw.dev/nix"
          "https://nix-gaming.cachix.org"
          "https://artcraft.cachix.org"
          "https://cache.manic.systems"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.soopy.moe-1:0RZVsQeR+GOh0VQI9rvnHz55nVXkFardDqfm4+afjPo="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
          "nix:IbdGpiigjEu45Imugs8y6OM6mDSbYr0Zf3Q2E6yz+Xc="
          "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
          "artcraft.cachix.org-1:DVvueuBTTIU1ZMP8eNCGTr1oYvCfBik3uGicXhM0dXs="
          "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
        ];
      };
      generateNixPathFromInputs = true;
      generateRegistryFromInputs = true;
      linkInputs = true;
    };
  };
}
