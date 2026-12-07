{
  config,
  lib,
  pkgs,
  namespace,
  ...
}: let
  inherit (lib) types mkIf;
  inherit (lib.${namespace}) mkOpt;

  cfg = config.${namespace}.hardware.audio;
in {
  options.${namespace}.hardware.audio = with types; {
    enable = lib.mkEnableOption "audio support";
    extra-packages = mkOpt (listOf package) [
      pkgs.qjackctl
      pkgs.pipewire.jack # provides the pw-jack wrapper
      pkgs.easyeffects
    ] "Additional packages to install.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs;
      [
        pulsemixer
        pavucontrol
        crosspipe
      ]
      ++ cfg.extra-packages;

    ${namespace} = {
      user.extraGroups = ["audio"];
    };

    # Disable audio power saving to prevent crackling
    boot.extraModprobeConfig = ''
      options snd_hda_intel power_save=0
    '';

    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;

      # NOTE: Depends on nix-gaming flake
      lowLatency.enable = true;
    };
  };
}
