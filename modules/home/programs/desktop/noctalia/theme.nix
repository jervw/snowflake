{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) getExe mkIf mkForce;

  cfg = config.${namespace}.programs.desktop.noctalia;
in {
  config = mkIf cfg.enable {
    programs.noctalia.settings.theme = {
      source = "wallpaper";

      templates = {
        builtin_ids = ["btop" "foot" "gtk3" "gtk4" "luciole" "niri" "qt" "umbriel"];
        community_ids = ["claude-code" "pywalfox" "discord" "heroiclauncher" "prismlauncher" "steam" "obs" "zathura" "zellij" "papirus-icons" "bat" "yazi"];
        user.mitos = mkIf config.programs.mitos.enable {
          input_path = "${./templates/mitos/mitos.toml}";
          output_path = "${config.xdg.configHome}/mitos/themes/noctalia.toml";
          post_hook = getExe (pkgs.writeShellApplication {
            name = "mitos-reload";
            runtimeInputs = [pkgs.procps];
            # Match names exactly: SIGUSR1 kills processes that do not handle it.
            # .ms-wrapped is the binary name under Nix's wrapProgram.
            text = ''
              pkill -USR1 -x 'ms|\.ms-wrapped' || true
            '';
          });
        };
      };
    };

    wayland.windowManager.niri.extraConfig = lib.mkBefore ''
      include "noctalia.kdl" optional=true
    '';

    programs = {
      mitos.settings.theme = mkForce "noctalia";
      foot.settings.main.include = "${config.xdg.configHome}/foot/themes/noctalia";
      zathura.extraConfig = "include noctaliarc";
      bat.config.theme = "noctalia";
      zellij.settings.theme = "noctalia";
      umbriel.settings.include.optional.files = ["${config.xdg.configHome}/umbriel/noctalia.toml"];
    };
  };
}
