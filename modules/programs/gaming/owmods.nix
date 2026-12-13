{
  config,
  lib,
  pkgs,
  ...
}:

{
  flake.homeModules.gaming =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {

      options.programs.owmods.enable = lib.mkEnableOption "owmods";

      config =
        let
          _check = lib.mkIf config.programs.owmods.enable;
        in
        {
          programs.owmods.enable = lib.mkDefault false;
          home.packages = _check [
            pkgs.owmods-gui
            pkgs.owmods-cli
          ];

          home.preserve.directories = _check [
            ".local/share/OuterWildsModManager"
          ];
        };

    };
}
