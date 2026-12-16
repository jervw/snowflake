{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.programs.tools.starship;
in {
  options.${namespace}.programs.tools.starship = {
    enable = lib.mkEnableOption "starship prompt";
  };

  config = mkIf cfg.enable {
    programs.starship = {
      enable = true;
      presets = [
        "nerd-font-symbols"
        "no-runtime-versions"
      ];
      settings.character.disabled = true;
    };

    programs.nushell.extraConfig = let
      arrow = symbol: ''{|| $"(ansi (if $env.LAST_EXIT_CODE == 0 { 'green_bold' } else { 'red_bold' }))${symbol}(ansi reset) " }'';
    in ''
      $env.PROMPT_INDICATOR_VI_INSERT = ${arrow "❯"}
      $env.PROMPT_INDICATOR_VI_NORMAL = ${arrow "❮"}
    '';
  };
}
