{
  self,
  inputs,
  config,
  ...
}:
{

  flake.nixosModules.common-utils =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      check = config.headless-check;
    in
    {

      services.pipewire = lib.mkDefault {

        enable = check;
        audio.enable = check;
        wireplumber.enable = check;

        # other audio outputs
        alsa.enable = check;
        alsa.support32Bit = check;
        pulse.enable = check;
      };

      # enable realtime audio
      security.rtkit.enable = lib.mkDefault check;

    };

  flake.homeModules.common-utils =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    {

      services.pipewire.enable = lib.mkDefault osConfig.services.pipewire.enable;

      home.preserve.directories = lib.mkIf osConfig.services.pipewire.wireplumber.enable [
        ".local/state/wireplumber"
      ];

    };

}
