# stylix manages system colors, integrates into apps
# manually set colors using config.lib.stylix.colors
#
# additional docs:
# - https://nix-community.github.io/stylix/styling.html#general-colors
{
  self,
  inputs,
  config,
  ...
}:
{

  flake.nixosModules.base =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

      stylix = {
        enable = lib.mkDefault true;
        autoEnable = lib.mkDefault true;

        base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/kanagawa.yaml";

        cursor = lib.mkDefault {
          name = "phinger-cursors-dark";
          package = pkgs.phinger-cursors;
          size = 24;
        };

        icons.enable = true;
        icons.package = pkgs.papirus-icon-theme;
        icons.dark = "Papirus Dark";
        polarity = "dark";
      };
    };

  flake.homeModules.base =
    {
      lib,
      inputs,
      osConfig,
      pkgs,
      ...
    }:
    {

      stylix =
        let
          d = lib.mkDefault;
        in
        {
          enable = d osConfig.stylix.enable;

          # inherit system style by default
          base16Scheme = d osConfig.stylix.base16Scheme;

          # fonts in user modules

        };

    };

}
