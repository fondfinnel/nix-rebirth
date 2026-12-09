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
          # retro tab bar
          use_fancy_tab_bar = false;
          # window_frame.font_size = 9;

          # compatible with kitty graphics
          # safe default for me
          # currently does not work lol
          set_environment_variables.TERM = "xterm-kitty";

          # pivot_panes = lib.generators.mkLuaInline ''wezterm.plugin.require("https://github.com/chrisgve/pivot_panes.wezterm")'';
        };

        # TODO add plugins

        # extraConfig = ''wezterm.plugin.require("https://github.com/chrisgve/pivot_panes.wezterm")'';

        # extraConfig =
        #   let
        #     pivot_panes = pkgs.fetchFromGitHub {
        #       owner = "ChrisGVE";
        #       repo = "pivot_panes.wezterm";
        #       rev = "main";
        #       hash = "sha256-wX4ifRgVEaK7bf35LBbmbSCPJJxwDJUmv4exqe0TU6w=";
        #     };
        #   in
        #   ''
        #     ---@type Pivot
        #     local pivot_panes = wezterm.plugin.require("${pivot_panes}")
        #   '';

      };

    };

}
