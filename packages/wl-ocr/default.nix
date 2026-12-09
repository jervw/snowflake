{
  writeShellScriptBin,
  lib,
  grim,
  libnotify,
  slurp,
  tesseract5,
  wl-clipboard,
  langs ? ["eng" "fin" "jpn" "jpn_vert" "spa"],
}: let
  _ = lib.getExe;
  tesseract = tesseract5.override {enableLanguages = langs;};
in
  # Credit to @fufexan
  writeShellScriptBin "wl-ocr" ''
    ${_ grim} -g "$(${_ slurp})" -t ppm - | ${_ tesseract} -l ${lib.concatStringsSep "+" langs} - - | ${wl-clipboard}/bin/wl-copy
    echo "$(${wl-clipboard}/bin/wl-paste)"
    ${_ libnotify} -- "$(${wl-clipboard}/bin/wl-paste)"
  ''
