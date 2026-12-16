{
  config,
  lib,
  inputs,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf optionalString;

  cfg = config.${namespace}.programs.shells.nushell;
  inherit (config.${namespace}) user;
  nixIndex = config.programs.nix-index;
  runOnce =
    if config.programs.nix-index-database.comma.enable
    then ", ($cmd)"
    else "nix shell nixpkgs#($attrs | first) -c ($cmd)";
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

    home-manager.users.${user.name}.programs.nushell.extraConfig =
      optionalString config.programs.gnupg.agent.enable ''
        $env.GPG_TTY = (try { ^tty | str trim } catch { "" })
      ''
      + optionalString nixIndex.enable ''
        $env.config.hooks.command_not_found = {|cmd|
          let attrs = (
            ^${nixIndex.package}/bin/nix-locate --minimal --no-group --type x --type s --whole-name --at-root $"/bin/($cmd)"
            | complete
            | get stdout
            | lines
            | str replace --regex '\.out$' ""
          )
          if ($attrs | is-not-empty) {
            let packages = ($attrs | each {|attr| $"  nixpkgs#($attr)" } | str join "\n")
            # Nushell drops a hook result that comes straight out of a pipeline.
            $"'($cmd)' is provided by:\n($packages)\nRun it once with: ${runOnce}"
          }
        }
      '';

    programs.inshellah = {
      enable = true;
      # The module default rebuilds against our nixpkgs, which misses cache.manic.systems.
      package = inputs.inshellah.packages.${pkgs.stdenv.hostPlatform.system}.default;
      extraScrapePackages = config.home-manager.users.${user.name}.home.packages;
      maxCompletions = 100;
    };
  };
}
