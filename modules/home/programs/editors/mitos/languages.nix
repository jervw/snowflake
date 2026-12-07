{
  config,
  lib,
  pkgs,
  inputs,
  host,
  namespace,
  ...
}: let
  cfg = config.${namespace}.programs.editors.mitos;
  copilot = {
    name = "copilot";
    only-features = ["inline-completion"];
  };
in {
  config = lib.mkIf cfg.enable {
    programs.mitos.extraPackages = with pkgs; [
      # Markdown
      marksman

      # Rust
      cargo
      clippy
      rustc
      rustfmt

      # Go
      delve
      go
      golangci-lint
      golangci-lint-langserver
      gopls

      # Zig
      zig
      zls
    ];

    programs.mitos.languages = {
      language = [
        {
          name = "nix";
          auto-format = true;
          language-servers = ["nixd" copilot];
          formatter = {
            command = lib.getExe pkgs.alejandra;
            args = ["-q"];
          };
        }
        {
          name = "rust";
          language-servers = ["rust-analyzer" copilot];
          auto-format = true;
        }
        {
          name = "python";
          auto-format = true;
          language-servers = [
            {alternatives = ["ty" "basedpyright" "pyright" "pylsp" "jedi" "zuban"];}
            {
              name = "ruff";
              only-features = ["diagnostics" "code-action" "format"];
            }
            copilot
          ];
        }
        {
          name = "go";
          language-servers = ["gopls" "golangci-lint-lsp" copilot];
        }
        {
          name = "zig";
          language-servers = ["zls" copilot];
        }
        {
          name = "markdown";
          language-servers = ["marksman" "mpls"];
        }
      ];

      language-server = {
        copilot = {
          command = lib.getExe pkgs.copilot-language-server;
          args = ["--stdio"];
          config = {
            editorInfo = {
              name = "Mitos";
              version = lib.getVersion config.programs.mitos.package;
            };
            editorPluginInfo = {
              name = "copilot-language-server";
              version = lib.getVersion pkgs.copilot-language-server;
            };
          };
        };
        mpls = {
          command = lib.getExe pkgs.mpls;
          args = ["--dark-mode" "--enable-emoji"];
        };
        rust-analyzer = {
          command = "${pkgs.rust-analyzer}/bin/rust-analyzer";
          timeout = 120;
          config.check.command = "clippy";
        };
        nixd = {
          command = "${pkgs.nixd}/bin/nixd";
          args = ["--inlay-hints=true"];
          config.nixd.options = let
            options = "(builtins.getFlake \"${inputs.self}\").nixosConfigurations.${host}.options";
          in {
            nixos.expr = options;
            home-manager.expr = options + ".home-manager.users.type.getSubOptions []";
          };
        };
        ty.command = lib.getExe pkgs.ty;
        basedpyright = {
          command = "${pkgs.basedpyright}/bin/basedpyright-langserver";
          config.basedpyright.analysis = {
            typeCheckingMode = "basic";
            autoImportCompletions = true;
          };
        };
        ruff.command = lib.getExe pkgs.ruff;
      };
    };
  };
}
