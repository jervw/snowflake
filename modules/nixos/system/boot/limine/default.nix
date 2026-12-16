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
      extraEntries = optionalString (cfg.windowsEsp != null) ''
        /Windows 11
            protocol: efi
            path: guid(${cfg.windowsEsp}):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
    };
  };
}
