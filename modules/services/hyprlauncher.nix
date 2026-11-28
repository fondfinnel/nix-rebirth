{
  self,
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

{
  flake.homeModules.hyprlauncher = { ... }: {
    imports = [ self.homeModules.hyprtoolkit ];
    services.hyprlauncher = {
      enable = true;

      settings = {
        general.grab_focus = true;
        cache.enabled = true;
      };
    };
  };
}
