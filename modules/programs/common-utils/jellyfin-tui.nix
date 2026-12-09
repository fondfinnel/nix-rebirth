{
  self,
  inputs,
  config,
  ...
}:

{

  flake.homeModules.common-utils =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    {

      options.programs.jellyfin-tui.enable = lib.mkEnableOption "jellyfin-tui";

      config =
        let
          _tui = lib.mkIf (config.programs.jellyfin-tui.enable);
          _check = osConfig.headless-check;
        in
        {
          # default enabled on non-servers
          programs.jellyfin-tui.enable = lib.mkDefault _check;

          # install if jellyfin-tui is nenabled
          home.packages = _tui [ pkgs.jellyfin-tui ];

          home.preserve.directories = _tui [
            ".local/share/jellyfin-tui"
            ".config/jellyfin-tui"
          ];

        };

    };

}
