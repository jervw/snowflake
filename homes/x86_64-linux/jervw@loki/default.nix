{
  lib,
  namespace,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  nietos = {
    monitors = {
      "DP-1" = {
        transform = "normal";
        mode = {
          width = 2560;
          height = 1440;
          refreshRate = 164.999;
        };
      };

      "HDMI-A-1" = {
        transform = "normal";
        position = {
          x = 2560;
          y = 0;
        };
      };
    };

    user = enabled;

    services = {
      ollama = enabled;
      syncthing = enabled;
      voxtype = enabled;
    };

    system = {
      xdg = enabled;
    };

    suites = {
      core = enabled;
      desktop = enabled;
      gaming = enabled;
    };
  };

  wayland.windowManager.niri.settings.input.mouse.accel-profile = "flat";
  programs.umbriel.settings.input.mouse.accel_profile = "flat";

  programs.noctalia.settings.brightness.enable_ddcutil = true;
}
