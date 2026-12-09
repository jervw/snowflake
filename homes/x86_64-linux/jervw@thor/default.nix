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

    system = {
      xdg = enabled;
    };

    suites = {
      core = enabled;
    };
  };
}
