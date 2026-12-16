{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkDefault mkIf mkOption optionalString types;

  cfg = config.${namespace}.system.boot;
in {
  options.${namespace}.system.boot.windowsEsp = mkOption {
    type = types.nullOr types.str;
    default = null;
    description = "PARTUUID of the Windows EFI system partition to chainload from Limine";
  };

  config = mkIf (cfg.enable && cfg.loader == "limine") {
    boot.loader.limine = {
      enable = true;
      maxGenerations = mkDefault cfg.generationLimit;
      enrollConfig = mkDefault true;
      panicOnChecksumMismatch = mkDefault true;
      secureBoot.enable = cfg.secureBoot;
      # Tokyo Night
      style = {
        wallpapers = [];
        interface = {
          branding = config.networking.hostName;
          brandingColor = "bb9af7";
          helpHidden = true;
          helpColor = "7aa2f7";
          helpColorBright = "7dcfff";
        };
        graphicalTerminal = {
          background = "001a1b26";
          foreground = "c0caf5";
          brightForeground = "c0caf5";
          palette = "15161e;f7768e;9ece6a;e0af68;7aa2f7;bb9af7;7dcfff;a9b1d6";
          brightPalette = "414868;f7768e;9ece6a;e0af68;7aa2f7;bb9af7;7dcfff;c0caf5";
        };
      };
      extraEntries = optionalString (cfg.windowsEsp != null) ''
        /Windows 11
            protocol: efi
            path: guid(${cfg.windowsEsp}):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
    };
  };
}
