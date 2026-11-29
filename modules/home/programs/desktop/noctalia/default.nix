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
  options.${namespace}.programs.desktop.noctalia = {
    enable = lib.mkEnableOption "Enable Noctalia";
  };

  config = mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      settings = {
        audio = {
          enable_overdrive = true;
        };

        bar.default = {
          center = ["media"];
          end = ["tray" "status" "notifications" "clipboard" "network" "volume" "battery" "control-center" "clock" "session"];
          margin_edge = 5;
          margin_ends = 14;
          start = ["launcher" "workspaces"];
          thickness = 36;
          concave_edge_corners = false;
          opacity = 0.84;
        };

        backdrop.enabled = true;

        location.auto_locate = true;

        nightlight = {
          enabled = true;
        };

        osd.kinds = {
          media = false;
        };

        idle = {
          behavior_order = ["lock" "screen-off"];
          behavior = {
            lock = {
              enabled = true;
              action = "lock";
              timeout = 500.0;
            };
            screen-off = {
              enabled = true;
              action = "screen_off";
              timeout = 600.0;
            };
          };
        };

        shell = {
          avatar_path = "/home/jervw/pics/.face.jpg";
          font_family = "JetBrainsMono Nerd Font";
          greeter_sync.auto_sync = true;
          launch_apps_custom_command = "uwsm app -- $CMD";
          niri_overview_type_to_launch_enabled = true;
          screen_time_enabled = true;
        };

        theme = {
          mode = "dark";
          source = "wallpaper";
          wallpaper_scheme = "m3-content";

          templates = {
            builtin_ids = ["btop" "foot" "gtk3" "gtk4" "luciole" "niri" "qt" "umbriel"];
            community_ids = ["bat" "zathura" "discord" "papirus-icons" "pywalfox" "yazi" "zellij"];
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

        wallpaper = {
          # default.path = "~/pics/wallpapers/default.jpeg";
          directory = "~/pics/wallpapers";
          automation.enabled = true;
        };

        widget = {
          network.show_label = false;
          tray.drawer = true;
          volume.show_label = false;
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
