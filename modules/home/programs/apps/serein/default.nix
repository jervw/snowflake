{
  config,
  lib,
  inputs,
  pkgs,
  namespace,
  ...
}: let
  cfg = config.${namespace}.programs.apps.serein;
  serein = inputs.serein.packages.${pkgs.stdenv.hostPlatform.system}.serein;

  # The flake builds with the `development-data` feature, which defaults to
  # ~/.local/share/serein-development; Noctalia's serein template only writes to
  # ~/.local/share/serein.
  wrapped = pkgs.symlinkJoin {
    name = "serein-${serein.version}";
    paths = [serein];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/serein \
        --run 'export SEREIN_DATA_DIR="''${SEREIN_DATA_DIR:-''${XDG_DATA_HOME:-$HOME/.local/share}/serein}"'

      for desktop in $out/share/applications/*.desktop; do
        target=$(readlink -f "$desktop")
        rm "$desktop"
        substitute "$target" "$desktop" --replace-fail "${serein}/bin/serein" "$out/bin/serein"
      done
    '';
    inherit (serein) meta;
  };
in {
  options.${namespace}.programs.apps.serein = {
    enable = lib.mkEnableOption "Serein";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [wrapped];
  };
}
