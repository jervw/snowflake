{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  cfg = config.${namespace}.programs.editors.mitos;

  tomlFormat = pkgs.formats.toml {};

  friendlySnippets = scope: file:
    pkgs.runCommand "mitos-friendly-snippets-${scope}.toml" {
      nativeBuildInputs = [pkgs.jq pkgs.remarshal];
    } ''
      jq --arg scope ${scope} -f ${./friendly-snippets.jq} \
        ${pkgs.vimPlugins.friendly-snippets}/snippets/${file}.json > snippets.json
      remarshal -f json -t toml snippets.json $out
    '';
in {
  config = lib.mkIf cfg.enable {
    xdg.configFile = {
      "mitos/snippets/nix.toml".source = tomlFormat.generate "mitos-snippets-nix.toml" {
        snippet = [
          {
            name = "Snowfall module";
            prefix = "module";
            scope = "nix";
            description = "Snowfall-lib module with an enable option";
            body = ''
              {
                config,
                lib,
                namespace,
                ...
              }: let
                inherit (lib) mkEnableOption mkIf;

                cfg = config.\''${namespace}.''${1:programs.category.name};
              in {
                options.\''${namespace}.$1 = {
                  enable = mkEnableOption "''${2:description}";
                };

                config = mkIf cfg.enable {
                  $0
                };
              }'';
          }
        ];
      };
      "mitos/snippets/friendly-nix.toml".source = friendlySnippets "nix" "nix";
      "mitos/snippets/friendly-markdown.toml".source = friendlySnippets "markdown" "markdown";
      "mitos/snippets/friendly-bash.toml".source = friendlySnippets "bash" "shell/shell";
    };
  };
}
