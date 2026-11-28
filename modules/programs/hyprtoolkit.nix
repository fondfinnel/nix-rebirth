{
  config,
  lib,
  pkgs,
  ...
}:

{
  flake.homeModules.hyprtoolkit = { lib, config, ... }: {
    programs.hyprtoolkit.enable = true;
    programs.hyprtoolkit.settings = with config.lib.stylix.colors; {
      background = "0xff${base00}";
      base = "0xff${base01}";
      alternative_base = "0xff${base00}";
      accent = "0xff${base0D}";
      alternative_accent = "0xff${base03}";
      text = "0xff${base05}";
      bright_text = "0xff${base04}";
    };
  };
}
