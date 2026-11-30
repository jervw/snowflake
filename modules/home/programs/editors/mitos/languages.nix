{
  config,
  lib,
  pkgs,
  inputs,
  namespace,
  ...
}: let
  cfg = config.${namespace}.programs.editors.mitos;
in {
  config = lib.mkIf cfg.enable {
    programs.mitos.languages = {
      language = [
        {
          name = "nix";
          auto-format = true;
          language-servers = ["nixd"];
          formatter = {
            command = lib.getExe pkgs.alejandra;
            args = ["-q"];
          };
        }
        {
          name = "rust";
          language-servers = ["rust-analyzer"];
          auto-format = true;
        }
        {
          name = "python";
          language-servers = [
            "pyright"
            {
              name = "ruff";
              only-features = ["diagnostics" "code-action" "format"];
            }
          ];
          auto-format = true;
        }
        {
          name = "markdown";
          language-servers = ["marksman" "mpls"];
        }
        {
          name = "typescript";
          shebangs = ["deno"];
          roots = ["deno.json" "deno.jsonc" "package.json"];
          language-servers = ["deno-lsp"];
          auto-format = true;
        }
      ];

      language-server = {
        mpls = {
          command = lib.getExe pkgs.mpls;
          args = ["--dark-mode" "--enable-emoji"];
        };
        clangd = {
          command = "${pkgs.clang-tools}/bin/clangd";
          clangd.fallbackFlags = ["-std=c++2b"];
        };
        rust-analyzer = {
          command = "${pkgs.rust-analyzer}/bin/rust-analyzer";
          timeout = 120;
          config.check = {
            command = "clippy";
          };
        };
        nixd = {
          command = "${pkgs.nixd}/bin/nixd";
          args = ["--inlay-hints=true"];
          config.nixd.options = let
            options = "(builtins.getFlake \"${inputs.self}\").nixosConfigurations.loki.options";
          in {
            nixos.expr = options;
            home-manager.expr = options + ".home-manager.users.type.getSubOptions []";
          };
        };
        pyright = {
          command = "${pkgs.pyright}/bin/pyright-langserver";
          args = ["--stdio"];
          config = {
            reportUnusedImport = true;
            reportMissingTypeStubs = false;
            python.analysis = {
              typeCheckingMode = "basic";
              autoImportCompletions = true;
            };
          };
        };
        qmlls = {
          command = "${pkgs.kdePackages.qtdeclarative}/bin/qmlls";
          args = ["-E"];
        };
        ruff = {
          command = "${pkgs.ruff}/bin/ruff";
          args = ["server"];
        };
        deno-lsp = {
          command = "${pkgs.deno}/bin/deno";
          args = ["lsp"];
          config.deno = {
            enable = true;
            unstable = true;
            suggest.imports.hosts = {
              "https://deno.land" = true;
            };
            inlayHints = {
              parameterNames.enabled = "all";
              parameterTypes.enabled = true;
              variableTypes.enabled = true;
              propertyDeclarationTypes.enabled = true;
              functionLikeReturnTypes.enabled = true;
              enumMemberValues.enabled = true;
            };
          };
        };
      };
    };
  };
}
