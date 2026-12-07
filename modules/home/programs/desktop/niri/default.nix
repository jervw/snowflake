{
  lib,
  namespace,
  config,
  pkgs,
  ...
}: let
  cfg = config.${namespace}.programs.desktop.niri;
in {
  options.${namespace}.programs.desktop.niri = {
    enable = lib.mkEnableOption "niri";
  };

  imports = lib.snowfall.fs.get-non-default-nix-files ./.;

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.${namespace}.perf-mode];

    wayland.windowManager.niri = {
      enable = true;
      systemd.enable = false;
      extraConfig = lib.mkAfter ''
        include "perf-mode.kdl" optional=true
      '';
    };
  };
}
