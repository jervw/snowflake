{
  config,
  lib,
  namespace,
  ...
}: let
  cfg = config.${namespace}.programs.desktop.noctalia;
in {
  options.${namespace}.programs.desktop.noctalia = {
    enable = lib.mkEnableOption "Enable Noctalia";
  };

  imports = lib.snowfall.fs.get-non-default-nix-files-recursive ./.;

  config = lib.mkIf cfg.enable {
    programs.noctalia.enable = true;
  };
}
