{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    quadlet-nix.url = "github:SEIAROTg/quadlet-nix";
    inshellah.url = "github:manic-systems/inshellah";
    nix-gaming.url = "github:fufexan/nix-gaming";
    noctalia.url = "github:noctalia-dev/noctalia-shell";
    luciole.url = "github:noctalia-dev/luciole/cachix";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    celler = {
      url = "github:celler-cache/celler/v1.0.0-rc.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord = {
      url = "github:FlameFlag/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    serein.url = "github:ViceVerse-cz/Serein/v1.0.0-nightly.20261205.116";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    snowfall-lib = {
      url = "github:anntnzrb/snowfall-lib";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mitos = {
      url = "github:mitos-editor/mitos/v0.2.1";
      flake = false;
    };

    znserver = {
      url = "github:ZenNotes/znserver/v2.98.0";
      flake = false;
    };
  };

  outputs = inputs:
    inputs.snowfall-lib.mkFlake {
      inherit inputs;

      src = ./.;

      snowfall = {
        namespace = "nietos";
        meta = {
          name = "nietos";
          title = "Nietos";
        };
      };

      channels-config = {
        allowUnfree = true;
      };

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      systems.modules.nixos = with inputs; [
        agenix.nixosModules.default
        celler.nixosModules.cellerd
        impermanence.nixosModule
        inshellah.nixosModules.default
        nix-index.nixosModules.nix-index
        quadlet-nix.nixosModules.quadlet
        nix-gaming.nixosModules.pipewireLowLatency
        nix-gaming.nixosModules.platformOptimizations
        umbriel.nixosModules.default
      ];

      homes.modules = with inputs; [
        agenix.homeManagerModules.default
        noctalia.homeModules.default
        luciole.homeModules.default
        nixcord.homeModules.nixcord
        umbriel.homeModules.default
      ];

      outputs-builder = channels: {
        formatter = inputs.treefmt-nix.lib.mkWrapper channels.nixpkgs {
          projectRootFile = "flake.nix";
          programs = {
            alejandra.enable = true;
            statix.enable = true;
            deadnix.enable = true;
            mdformat.enable = true;
          };
        };
      };
    };
}
