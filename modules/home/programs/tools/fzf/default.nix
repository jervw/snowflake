{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.programs.tools.fzf;
in {
  options.${namespace}.programs.tools.fzf = {
    enable = lib.mkEnableOption "fzf";
  };

  config = mkIf cfg.enable {
    programs.fzf = {
      enable = true;
      historyWidget.command = ""; # Using atuin's history manager
      defaultCommand = "${lib.getExe pkgs.fd} --type=f --hidden --exclude=.git";
    };

    # Vendor autoloads such as inshellah's run after config.nu and replace the
    # external completer that fzf wrapped there, so wrap it again afterwards.
    xdg.configFile."nushell/autoload/fzf-completion.nu" = mkIf config.programs.fzf.enableNushellIntegration {
      text = ''
        hide-env --ignore-errors __fzf_completer_registered
        source ${config.programs.fzf.package}/share/fzf/completion.nu
      '';
    };
  };
}
