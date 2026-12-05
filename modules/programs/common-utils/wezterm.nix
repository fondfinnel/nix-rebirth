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
      ...
    }:
    {

      programs.wezterm = {
        enable = lib.mkDefault false;

        settings = {
          # it's nice but does not show status best under nix
          # use_fancy_tab_bar = false;
          window_frame.font_size = 8;

          # compatible with kitty graphics
          # safe default for me
          set_environment_variables.TERM = "xterm-kitty";
        };

      };

    };

}
