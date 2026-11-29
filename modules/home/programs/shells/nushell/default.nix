{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.${namespace}.programs.shells.nushell;
in {
  options.${namespace}.programs.shells.nushell = {
    enable = mkEnableOption "Enable Nushell shell";
  };

  config = mkIf cfg.enable {
    programs.nushell = {
      enable = true;
      settings = {
        show_banner = false;
        buffer_editor = "ms";
        highlight_resolved_externals = true;
        rm.always_trash = true;

        completions.algorithm = "fuzzy";
      };
    };
  };
}
