{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.system.fonts;
in {
  options.${namespace}.system.fonts = {
    enable = lib.mkEnableOption "font management";
  };

  config = mkIf cfg.enable {
    fonts = {
      # Not redundant: services.graphical-desktop sets this to mkDefault true.
      enableDefaultPackages = false;
      packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        maple-mono.NF
        jetbrains-mono
        noto-fonts
        noto-fonts-color-emoji
        noto-fonts-cjk-sans
        font-awesome
        material-symbols
      ];
    };
  };
}
