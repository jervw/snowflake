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
      syncthing = {
        enable = true;
        versioning = true;
      };
    };

    # Headless, so no ZenNotes desktop app to talk to.
    programs.tools.mcp.zennotes = false;

    system = {
      xdg = enabled;
    };

    suites = {
      core = enabled;
    };
  };
}
