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
    enable = mkEnableOption "Mitos editor";
  };

  config = mkIf cfg.enable {
    home.shellAliases.hx = "ms";

    programs.mitos = {
      enable = true;
      defaultEditor = true;

      settings = {
        theme = "zed_onedark";

        editor = {
          icons = true;
          line-number = "relative";
          text-width = 100;

          breadcrumb.enable = true;
          bufferline.show = "multiple";
          command-line.show = "auto";
          gutters.line-numbers.min-width = 1;
          indent-guides.render = true;
          indent.smart-tab.enable = false;
          inline-completion.auto-trigger = false;
          lsp.code-lenses.enable = false;
          rainbow-brackets.enable = true;
          scroll.smooth = true;

          cursor.shape = {
            insert = "bar";
            normal = "underline";
            select = "bar";
          };
          file-explorer = {
            git-exclude = true;
            git-global = true;
            git-ignore = true;
          };
          rulers = {
            columns = [101];
            style = "glyph";
          };
          soft-wrap = {
            enable = true;
            max-wrap = 25;
          };
          spelling = {
            languages = ["en_US"];
            ignore-regexes = ["^[A-Z0-9_]+$"];
            min-word-length = 3;
          };
          statusline = {
            mode.color = true;
            right = ["diagnostics" "code-action-hint" "selections" "register" "search-position" "spinner" "position" "file-encoding"];
          };
          whitespace.characters = {
            newline = "⏎";
            tab = "→";
          };
        };

        commands = {
          ":c" = ":buffer-close";
          ":f" = ":format";
          ":W" = ":write";
          ":Wq" = ":write-quit";
          ":WQ" = ":write-quit";
          ":X" = ":exit";

          ":copilot" = ":toggle inline-completion.auto-trigger";
          ":hints" = ":toggle lsp.inlay-hints.enable";
          ":nospell" = ":set-spelling-language off";

          ":browse" = '':sh gh browse "%{buffer_name}:%{cursor_line}"'';
          ":copy-path" = '':sh wl-copy "%{buffer_name}"'';
          ":repo" = ":sh gh repo view --web";
        };

        keys = {
          normal = {
            A-w = "move_next_sub_word_start";
            A-b = "move_previous_sub_word_start";
            A-e = "move_next_sub_word_end";
            A-E = "move_previous_sub_word_end";

            X = ["extend_line_up" "extend_to_line_bounds"];
            A-x = "extend_line_above";

            A-p = "paste_after_all";
            A-P = "paste_before_all";

            C-w.x = ":bc";

            space = {
              c = {
                label = "LSP workspace command";
                command = ":lsp-workspace-command";
              };
              m = "snippet_picker";
              n = {
                label = "Yazi";
                command = '':open %sh_interactive{f=$(mktemp); yazi "%{buffer_name}" --chooser-file="$f" </dev/tty >/dev/tty; cat "$f"; rm -f "$f"}'';
              };
              o = {
                label = "Open repo in browser";
                command = ":repo";
              };
            };
          };

          select = {
            X = ["extend_line_up" "extend_to_line_bounds"];
            A-x = "extend_line_above";

            A-p = "paste_after_all";
            A-P = "paste_before_all";
          };

          insert = {
            A-n = "snippet_next_choice";
            A-p = "snippet_previous_choice";

            C-y = "inline_completion_accept";
            C-e = "inline_completion_dismiss";
            "A-\\" = "inline_completion_trigger";
            "A-]" = "inline_completion_next";
            "A-[" = "inline_completion_previous";
          };

          buffer-picker.C-x = "close_buffer";
        };
      };
    };
  };
}
