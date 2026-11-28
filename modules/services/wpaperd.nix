{
  self,
  inputs,
  config,
  pkgs,
  ...
}:
{

  flake.homeModules.wpaperd =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      backuppape = pkgs.nixos-artwork.wallpapers.binary-black;
      papedirectory =
        # "/mnt/NAS/Media/Photos/DSLR/wallpaper";
        # "/mnt/NAS/Media/Photos/Wallpapers/anime-manga/specific/Neon Genesis Evangelion";
        # "/mnt/NAS/Media/Photos/Wallpapers";
        "/mnt/NAS/Media/Photos/Wallpapers-gen2";
      check2 = osConfig.headless-check;
    in
    {

      services.wpaperd = {
        enable = lib.mkDefault check2;

        settings.default = lib.mkDefault {
          path = lib.mkDefault (if osConfig.device-type == "primary" then papedirectory else backuppape);
          duration = if osConfig.device-type == "primary" then "5m" else "1h";
          mode = "center"; # use fit-border-color when it gets the next version
          sorting = "random";

          transition = lib.mkDefault {
            linear-blur.intensity = 0.01;
            # doom.bars = 30;
            # dreamy = 1500;
            # dreamy-zoom.scale = 1.2;
            # film-burn = 300;
            # fade = 300;
            # glitch-memories = 1500;
            # glitch-displace = 1500;
          };
          # symlink = "${config.home.homeDirectory}/wpaperd-%PORT%";
        };

      };

      # fix for wpaperd, see https://github.com/danyspin97/wpaperd/issues/117
      # would need fixed after lua rewrite
      wayland.windowManager.hyprland.settings.render.expand_undersized_textures = false;

      programs.wlr-which-key.settings.menu = [
        {
          key = "w";
          desc = "wpaperd";
          submenu = [
            {
              key = "n";
              desc = "next wallpaper";
              cmd = "${pkgs.wpaperd}/bin/wpaperctl next";
            }
            {
              key = "p";
              desc = "next wallpaper";
              cmd = "${pkgs.wpaperd}/bin/wpaperctl previous";
            }
          ];
        }
      ];
    };

}
