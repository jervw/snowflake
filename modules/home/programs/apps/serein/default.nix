{
  config,
  lib,
  inputs,
  pkgs,
  namespace,
  ...
}: let
  cfg = config.${namespace}.programs.apps.serein;
in {
  options.${namespace}.programs.apps.serein = {
    enable = lib.mkEnableOption "Serein";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [inputs.serein.packages.${pkgs.stdenv.hostPlatform.system}.serein];
  };
}
