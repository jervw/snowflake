{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  cfg = config.${namespace}.hardware.video.intel;
in {
  options.${namespace}.hardware.video.intel = {
    enable = lib.mkEnableOption "support for intel graphics";
  };

  config = mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      extraPackages = [pkgs.intel-media-driver];
    };
  };
}
