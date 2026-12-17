{
  config,
  inputs,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.${namespace}.programs.desktop.noctalia;
in {
  config = mkIf cfg.enable {
    age.secrets.radicale-jervw = {
      file = "${inputs.self}/secrets/radicale-jervw.age";
      path = "${config.home.homeDirectory}/.local/state/agenix/radicale-jervw";
    };

    programs.noctalia.settings = {
      audio = {
        enable_overdrive = true;
        enable_sounds = false;
      };

      backdrop.enabled = true;

      calendar = {
        enabled = true;
        account.radicale = {
          type = "caldav";
          name = "Calendar";
          provider = "custom";
          server_url = "https://cal.jervw.dev/";
          username = "jervw";
          calendars = [];
          credential_source = "file";
          password_file = config.age.secrets.radicale-jervw.path;
        };
      };

      control_center = {
        show_shortcut_labels = false;
        width = 800;
        shortcuts = map (type: {inherit type;}) [
          "wifi"
          "bluetooth"
          "caffeine"
          "nightlight"
          "noctalia/wallhaven:shortcut"
          "power_profile"
        ];
      };

      dock = {
        enabled = true;
        active_monitor_only = true;
        launcher_position = "start";
        reserve_space = false;
        show_dots = true;
        smart_auto_hide = true;
      };

      location.auto_locate = true;

      nightlight.enabled = true;

      notification.history_retention_hours = 6;

      osd.kinds.media = false;

      idle = {
        pre_action_fade_seconds = 5;
        # Declaring a behavior replaces Noctalia's built-in entry, so action and timeout must stay.
        behavior = {
          lock = {
            enabled = true;
            action = "lock";
            timeout = 600.0;
          };
          screen-off = {
            enabled = true;
            action = "screen_off";
            timeout = 660.0;
          };
        };
      };

      shell = {
        avatar_path = "/home/jervw/pics/.face.jpg";
        clipboard_auto_paste = "off";
        font_family = "JetBrainsMono Nerd Font";
        greeter_sync.auto_sync = true;
        launch_apps_custom_command = "uwsm app -- $CMD";
        niri_overview_type_to_launch_enabled = true;
        polkit_agent = true;
        screen_time_enabled = true;

        launcher = {
          category_icons_only = true;
          layout = "simple";
          show_app_origin_indicator = false;
        };

        panel.clipboard_position = "auto";
        screen_corners.enabled = true;

        session.actions = [
          {
            action = "lock";
            shortcut = "1";
          }
          {
            action = "logout";
            shortcut = "2";
          }
          {
            action = "reboot";
            shortcut = "3";
          }
          {
            action = "lock_and_suspend";
            enabled = false;
            shortcut = "3";
          }
          {
            action = "shutdown";
            shortcut = "4";
            variant = "destructive";
          }
        ];
      };

      wallpaper = {
        # default.path = "~/pics/wallpapers/default.jpeg";
        directory = "~/pics/wallpapers";
        automation.enabled = true;
        transition = ["fade"];
        transition_duration = 500;
      };
    };
  };
}
