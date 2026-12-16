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
    enable = mkEnableOption "Nushell as the login shell, with completions via inshellah";
  };

  config = mkIf cfg.enable {
    # Not programs.nushell.enable: its pathsToLink "/share/nushell" makes the
    # per-user profile's vendor/autoload a read-only link into home-manager-path,
    # so inshellah's extraSetup fails, and package externs would bypass inshellah.
    environment.systemPackages = [pkgs.nushell];
    environment.shells = [pkgs.nushell];
    users.users.${user.name}.shell = pkgs.nushell;

    programs.inshellah = {
      enable = true;
      # The module default rebuilds against our nixpkgs, which misses cache.manic.systems.
      package = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
      extraScrapePackages = config.home-manager.users.${user.name}.home.packages;
      maxCompletions = 100;
    };
  };
}
