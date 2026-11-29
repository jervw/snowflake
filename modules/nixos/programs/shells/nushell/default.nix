{
  config,
  lib,
  inputs,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;

  cfg = config.${namespace}.programs.shells.nushell;
  inherit (config.${namespace}) user;
in {
  options.${namespace}.programs.shells.nushell = {
    enable = mkEnableOption "Enable Nushell completions via inshellah";
  };

  config = mkIf cfg.enable {
    programs.inshellah = {
      enable = true;
      # The module default rebuilds against our nixpkgs, which misses cache.manic.systems.
      package = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
      extraScrapePackages = config.home-manager.users.${user.name}.home.packages;
      maxCompletions = 100;
    };
  };
}
