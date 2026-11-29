{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf optional optionalAttrs;

  cfg = config.${namespace}.programs.desktop.noctalia;
  voxtype = config.${namespace}.services.voxtype.enable;
in {
  config = mkIf cfg.enable {
    programs.noctalia.settings = {
      bar.default = {
        margin_edge = 5;
        margin_ends = 14;
        thickness = 36;
        concave_edge_corners = false;
        background_opacity = 0.84;

        start = ["bar" "workspaces"];
        center = ["media"];
        end = ["tray" "group:g1" "group:g2" "clock" "notifications"];

        capsule_group = [
          {
            id = "g1";
            accordion_direction = "start";
            members = ["volume"] ++ optional voxtype "status" ++ ["bluetooth" "network" "bar_2"];
          }
          {
            id = "g2";
            accordion = true;
            members = ["airpods" "widget_2" "battery"];
          }
        ];
      };

      widget =
        {
          tray = {
            drawer = false;
            hidden = ["Fcitx" "blueman"];
          };
          airpods.type = "harveywuk/airpods:airpods";
          bar.type = "noctalia/umbriel-companion:bar";
          bar_2.type = "riversyx/noctaproton-vpn:bar";
          widget_2 = {
            type = "vavadik/headsetcontrol:widget";
            hide_when_unavailable = true;
          };
        }
        // optionalAttrs voxtype {
          status.type = "gabedunn/voxtype:status";
        };
    };
  };
}
