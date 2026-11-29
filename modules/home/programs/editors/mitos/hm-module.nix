# Mirrors home-manager PR #10117. Once it is merged, evaluation fails with a
# duplicate `programs.mitos` declaration: delete this file then.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) literalExpression mkIf mkOption types;

  cfg = config.programs.mitos;
  tomlFormat = pkgs.formats.toml {};
in {
  options.programs.mitos = {
    enable = lib.mkEnableOption "mitos text editor";

    package = lib.mkPackageOption pkgs [namespace "mitos"] {nullable = true;};

    extraPackages = mkOption {
      type = with types; listOf package;
      default = [];
      example = literalExpression "[ pkgs.marksman ]";
      description = "Extra packages available to ms.";
    };

    extraConfig = mkOption {
      type = types.lines;
      default = "";
      description = ''
        Extra lines appended to the config file. Use this to keep the order of
        settings that matter, such as minor modes.
      '';
    };

    defaultEditor = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to configure {command}`ms` as the default editor using the
        {env}`EDITOR` and {env}`VISUAL` environment variables.
      '';
    };

    settings = mkOption {
      inherit (tomlFormat) type;
      default = {};
      description = ''
        Configuration written to {file}`$XDG_CONFIG_HOME/mitos/config.toml`.
      '';
    };

    languages = mkOption {
      type = types.addCheck tomlFormat.type builtins.isAttrs;
      default = {};
      description = ''
        Language specific configuration written to
        {file}`$XDG_CONFIG_HOME/mitos/languages.toml`.
      '';
    };

    ignores = mkOption {
      type = types.listOf types.str;
      default = [];
      example = [".build/" "!.gitignore"];
      description = "Paths globally ignored by the file picker, in `.gitignore` syntax.";
    };

    watcherIgnores = mkOption {
      type = types.listOf types.str;
      default = [];
      example = ["target/"];
      description = ''
        Paths ignored only by the file watcher, written to
        {file}`$XDG_CONFIG_HOME/mitos/filesentryignore`.
      '';
    };

    themes = mkOption {
      type = types.attrsOf (types.oneOf [tomlFormat.type types.path types.lines]);
      default = {};
      description = ''
        Each theme is written to
        {file}`$XDG_CONFIG_HOME/mitos/themes/<name>.toml`.
      '';
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.extraPackages != [] -> cfg.package != null;
        message = "programs.mitos.extraPackages requires programs.mitos.package to not be null";
      }
    ];

    home.packages = mkIf (cfg.package != null) [
      (
        if cfg.extraPackages == []
        then cfg.package
        else
          pkgs.symlinkJoin {
            name = "${lib.getName cfg.package}-wrapped-${lib.getVersion cfg.package}";
            paths = [cfg.package];
            preferLocalBuild = true;
            nativeBuildInputs = [pkgs.makeWrapper];
            postBuild = ''
              wrapProgram $out/bin/ms --suffix PATH : ${lib.makeBinPath cfg.extraPackages}
            '';
          }
      )
    ];

    home.sessionVariables = mkIf cfg.defaultEditor {
      EDITOR = "ms";
      VISUAL = "ms";
    };

    xdg.configFile = let
      onChange = "${pkgs.procps}/bin/pkill -USR1 -u $USER -x '(ms|\\.ms-wrapped)' || true";
      hasSettings = cfg.settings != {};
      hasExtraConfig = cfg.extraConfig != "";
    in
      {
        "mitos/config.toml" = mkIf (hasSettings || hasExtraConfig) {
          inherit onChange;
          source = let
            settingsFile = tomlFormat.generate "config.toml" cfg.settings;
            extraConfigFile = pkgs.writeText "extra-config.toml" (
              lib.optionalString hasSettings "\n" + cfg.extraConfig
            );
          in
            pkgs.runCommand "mitos-config.toml" {} ''
              cat ${lib.optionalString hasSettings settingsFile} ${extraConfigFile} > $out
            '';
        };
        "mitos/languages.toml" = mkIf (cfg.languages != {}) {
          inherit onChange;
          source = tomlFormat.generate "mitos-languages.toml" cfg.languages;
        };
        "mitos/ignore" = mkIf (cfg.ignores != []) {
          text = lib.concatLines cfg.ignores;
        };
        "mitos/filesentryignore" = mkIf (cfg.watcherIgnores != []) {
          text = lib.concatLines cfg.watcherIgnores;
        };
      }
      // lib.mapAttrs' (name: theme:
        lib.nameValuePair "mitos/themes/${name}.toml" {
          inherit onChange;
          source =
            if lib.isString theme
            then pkgs.writeText "mitos-theme-${name}" theme
            else if builtins.isPath theme || lib.isStorePath theme
            then theme
            else tomlFormat.generate "mitos-theme-${name}" theme;
        })
      cfg.themes;
  };
}
