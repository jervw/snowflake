{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.programs.tools.uv;
in {
  options.${namespace}.programs.tools.uv = {
    enable = lib.mkEnableOption "uv";
  };

  config = mkIf cfg.enable {
    programs.uv = {
      enable = true;
      settings = {
        python-downloads = "never";
        python-preference = "only-system";
      };
    };
  };
}
