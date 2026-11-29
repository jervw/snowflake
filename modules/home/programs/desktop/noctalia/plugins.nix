{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf optional;

  cfg = config.${namespace}.programs.desktop.noctalia;
  voxtype = config.${namespace}.services.voxtype.enable;
in {
  config = mkIf cfg.enable {
    programs.noctalia.settings = {
      plugins.enabled =
        optional voxtype "gabedunn/voxtype"
        ++ [
          "harveywuk/airpods"
          "noctalia/screen_recorder"
          "knyrps/nix-search"
          "riversyx/noctaproton-vpn"
          "noctalia/wallhaven"
          "noctalia/umbriel-companion"
        ];

      plugin_settings."harveywuk/airpods".ctl_path = "/run/current-system/sw/bin/librepods-ctl";
    };
  };
}
