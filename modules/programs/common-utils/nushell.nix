{
  self,
  inputs,
  config,
  ...
}:
{

  flake.homeModules.common-utils = { config, lib, ... }: {

    programs.nushell = {
      enable = lib.mkDefault true;

      shellAliases = config.home.shellAliases;
      loadSessionVariables = lib.mkDefault true;

    };

    programs.carapace.enable = lib.mkDefault config.programs.nushell.enable;

  };

}
