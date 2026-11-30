{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.${namespace}.programs.editors.mitos;
in {
  imports = lib.snowfall.fs.get-non-default-nix-files-recursive ./.;

  options.${namespace}.programs.editors.mitos = {
    enable = mkEnableOption "Enable Mitos editor";
  };

  config = mkIf cfg.enable {
    home.shellAliases.hx = "ms";

    programs.mitos = {
      enable = true;
      defaultEditor = true;

      settings = {
        theme = "zed_onedark";
        editor = {
          line-number = "relative";
          text-width = 100;
          icons = true;
          bufferline.show = "multiple";
          statusline = {
            mode.color = true;
            right = ["diagnostics" "code-action-hint" "selections" "register" "search-position" "position" "file-encoding"];
          };
          indent.smart-tab.enable = false;
          breadcrumb.enable = true;
          rainbow-brackets.enable = true;
          soft-wrap = {
            enable = true;
            max-wrap = 25;
          };
          whitespace.characters = {
            tab = "→";
            newline = "⏎";
          };
          cursor.shape = {
            insert = "bar";
            normal = "underline";
            select = "bar";
          };
          indent-guides.render = true;
          gutters.line-numbers.min-width = 1;
          lsp.code-lenses.enable = false;
          diff.engine = "auto";
          file-explorer = {
            git-ignore = true;
            git-global = true;
            git-exclude = true;
          };
          command-line.show = "auto";
          rulers = {
            columns = [101];
            style = "glyph";
          };
          spelling = {
            languages = ["en_US"];
            ignore-regexes = ["^[A-Z0-9_]+$"];
            min-word-length = 3;
          };
        };
        commands = {
          ":hints" = ":toggle lsp.inlay-hints.enable";
          ":browse" = '':sh gh browse "%{buffer_name}:%{cursor_line}"'';
          ":copy-path" = '':sh wl-copy "%{buffer_name}"'';
          ":repo" = ":sh gh repo view --web";
          ":nospell" = ":set-spelling-language off";
          ":f" = ":format";
          ":c" = ":buffer-close";
          ":W" = ":write";
          ":Wq" = ":write-quit";
          ":WQ" = ":write-quit";
          ":X" = ":exit";
        };
        keys.normal = {
          A-w = "move_next_sub_word_start";
          A-b = "move_previous_sub_word_start";
          A-e = "move_next_sub_word_end";
          A-E = "move_previous_sub_word_end";
          C-w.x = ":bc";
          X = ["extend_line_up" "extend_to_line_bounds"];
          A-x = "extend_line_above";
          A-p = "paste_after_all";
          A-P = "paste_before_all";
        };
        keys.normal.space = {
          t = {
            label = "Lazygit";
            command = ":echo %sh_interactive{lazygit </dev/tty >/dev/tty}";
          };
          c = {
            label = "LSP workspace command";
            command = ":lsp-workspace-command";
          };
          o = {
            label = "Open repo in browser";
            command = ":repo";
          };
          n = {
            label = "Yazi";
            command = '':open %sh_interactive{f=$(mktemp); yazi "%{buffer_name}" --chooser-file="$f" </dev/tty >/dev/tty; cat "$f"; rm -f "$f"}'';
          };
          m = "snippet_picker";
        };
        keys.buffer-picker.C-x = "close_buffer";
        keys.insert = {
          A-n = "snippet_next_choice";
          A-p = "snippet_previous_choice";
        };
        keys.select = {
          X = ["extend_line_up" "extend_to_line_bounds"];
          A-x = "extend_line_above";
          A-p = "paste_after_all";
          A-P = "paste_before_all";
        };
      };
    };
  };
}
