{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.programs.term.zellij;

  bind = key: action: {bind = {_args = [key];} // action;};
  directions = {
    h = "Left";
    j = "Down";
    k = "Up";
    l = "Right";
  };
  directionBinds = mod: action:
    lib.mapAttrsToList (key: dir: bind "${mod} ${key}" (action dir)) directions;
  scrollbackUnbinds = {unbind._args = ["PageDown" "PageUp" "Left" "Right" "Up" "Down"];};
in {
  options.${namespace}.programs.term.zellij = {
    enable = lib.mkEnableOption "Enable Zellij";
  };

  config = mkIf cfg.enable {
    programs.zellij = {
      enable = true;
      # TODO: Explore pkgs.zellijPlugins
      # plugins = [];
      settings = {
        simplified_ui = true;
        pane_frames = true;
        show_startup_tips = false;
        rounded_corners = true;
        show_release_notes = false;
        show_setup_screen = false;
        scrollback_editor = "ms";

        keybinds = {
          unbind._args = ["Alt Left" "Alt Down" "Alt Up" "Alt Right" "Alt =" "Alt +" "Alt -" "Ctrl n" "Ctrl h"];
          scroll = scrollbackUnbinds;
          search = scrollbackUnbinds;
          shared_except = {
            _args = ["locked"];
            _children =
              [
                (bind "Alt q" {CloseFocus = {};})
                (bind "Alt g" {
                  Run = {
                    _args = ["lazygit"];
                    name = "lazygit";
                    floating = true;
                    close_on_exit = true;
                    width = "80%";
                    height = "80%";
                    x = "10%";
                    y = "10%";
                  };
                })
              ]
              ++ directionBinds "Ctrl Alt" (dir: {Resize._args = ["Increase ${dir}"];})
              ++ directionBinds "Alt Shift" (dir: {MovePane._args = [dir];})
              ++ map (n: bind "Alt ${toString n}" {GoToTab._args = [n];}) (lib.range 1 9);
          };
        };

        terminal = {
          font = "JetBrainsMono Nerd Font";
          font_size = 12;
          opacity = 0.85;
          blur = true;
          padding = 4;
        };
      };
    };
  };
}
