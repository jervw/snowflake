{
  lib,
  namespace,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  nietos = {
    user = enabled;

    services = {
      syncthing = enabled;
    };

    system = {
      xdg = enabled;
    };

    suites = {
      core = enabled;
      desktop = enabled;
    };
  };

  # Work around to fix issue with cursor scaling on HIDPI
  home.pointerCursor.gtk.enable = lib.mkForce false;

  # The UHD 617 has no AV1 decoder, and high-quality scaling is too heavy for it.
  programs.mpv = {
    defaultProfiles = lib.mkForce [];
    config = {
      hwdec = "auto-safe";
      ytdl-format = "bestvideo[height<=?1080][vcodec!^=av01]+bestaudio/best";
    };
  };
}
