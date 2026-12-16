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
    enable = mkEnableOption "Nushell shell";
  };

  config = mkIf cfg.enable {
    programs.nushell = {
      enable = true;
      settings = {
        show_banner = false;
        buffer_editor = "ms";
        highlight_resolved_externals = true;
        rm.always_trash = true;

        edit_mode = "helix";
        cursor_shape = {
          helix_insert = "line";
          helix_normal = "underscore";
          helix_select = "line";
        };

        completions.algorithm = "fuzzy";
      };
    };
  };
}
