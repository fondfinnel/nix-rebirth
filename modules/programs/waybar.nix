{ self, inputs, ... }: {

  # TODO Clean up theme options
  flake.homeModules.waybar =
    {
      lib,
      config,
      osConfig,
      pkgs,
      ...
    }:
    let
      # myFont.font = "Mononoki Nerd Font Mono";
      # myFont.size = "10";
      # myFont.package = pkgs.nerd-fonts.mononoki;

      colors = with config.lib.stylix.colors.withHashtag; {
        border = base03;
        text = base05;
        background = base00;
      };
    in
    {

      programs.waybar = {
        enable = lib.mkDefault osConfig.headless-check;
        systemd.enable = config.programs.waybar.enable;

        # Style stolen from https://github.com/HeinzDev/Hyprland-dotfiles?tab=readme-ov-file
        style =
          let
            margin = "0px";
            anim = "steps(3)";
            main = config.lib.stylix.colors.withHashtag.base05;
            back = "${config.lib.stylix.colors.withHashtag.base00}66";
            back2 = config.lib.stylix.colors.withHashtag.base01;
            active = config.lib.stylix.colors.withHashtag.base02;
          in
          /* css */ ''
            * {
             font-size: 8pt;
             border-radius: 0px;
             transition-property: background-color;
             transition-duration: 0.2s;
             padding: 0;
             margin: 0;
            }
            @keyframes blink_red {
             to {
               background-color: rgb(242, 143, 173);
               color: rgb(26, 24, 38);
             }
            }
            .warning, .critical, .urgent {
             animation-name: blink_red;
             animation-duration: 1s;
             animation-timing-function: ${anim};
             animation-iteration-count: infinite;
             animation-direction: alternate;
            }
            window#waybar {
             background-color: transparent;
            }
            window > box {
             margin-left: ${margin};
             margin-right: ${margin};
             margin-top: ${margin};
             background-color: ${back};
             border-radius: ${margin};
             border: 0px solid ${colors.border};
            }
            #workspaces {
                   padding-left: 0px;
                   padding-right: 0px;
                   border-radius: 5px;
                 }
            #workspaces button {
                   padding-top: 0px;
                   padding-bottom: 0px;
                   padding-left: 2px;
                   padding-right: 2px;
                 }

            #workspaces button.visibile {
                   background-color: ${back2};
                   color: rgb(26, 24, 38);
                 }
            #workspaces button.active {
                   background-color: ${active};
                   color: ${main};
                 }
            #workspaces button.urgent {
                   color: rgb(26, 24, 38);
                 }
            #workspaces button:hover {
                   background-color: rgb(248, 189, 150);
                   color: rgb(26, 24, 38);
                 }
                 tooltip {
                   background: rgb(48, 45, 65);
                 }
                 tooltip label {
                   color: rgb(217, 224, 238);
                 }
            #mode, #clock, #memory, #temperature,#cpu,#mpd, #custom-wall, #temperature, #backlight, #pulseaudio, #network, #battery, #custom-powermenu, #custom-cava-internal {
                   padding-left: 2px;
                   padding-right: 2px;
                 }
                 /* #mode { */
                 /* 	margin-left: 10px; */
                 /* 	background-color: rgb(248, 189, 150); */
                 /*     color: rgb(26, 24, 38); */
                 /* } */
            #memory {
                   color: rgb(181, 232, 224);
                 }
            #cpu {
                   color: rgb(245, 194, 231);
                 }
            #clock {
                   color: ${main};
                   background-color: ${back2};
                   border-radius: 2px;
                 }
            #temperature {
                   color: rgb(150, 205, 251);
                 }
            #backlight {
                   color: rgb(248, 189, 150);
                 }
            #pulseaudio {
                   color: rgb(245, 224, 220);
                 }
            #network {
                   color: #ABE9B3;
                 }
            #network.disconnected {
                   color: rgb(255, 255, 255);
                 }
            #tray {
                   padding-right: 8px;
                   padding-left: 10px;
                 }
          '';

        settings.mainBar = {
          layer = "top";
          position = "top";
          height = 24;
          # Layout of the modules in the bar
          modules-left = [ "hyprland/workspaces" ];
          modules-center = [ "custom/waybar-mpris" ];
          modules-right = [
            "keyboard-state"
            "group/system"
          ]; # renders group with all the modules desired, mostly hidden

          # Modules settings
          "tray" = {
            icon-size = 14;
            spacing = 8;
          };
          "mpd" = {
            on-click = "mpc toggle";
            format = "{stateIcon} {artist} - {title} ({elapsedTime:%M:%S}/{totalTime:%M:%S})";
            max-length = 60;
            state-icons = {
              paused = "";
              playing = "";
            };
          };

          # group several modules together for less clutter
          "group/system" = {
            orientation = "horizontal";
            drawer = {
              trasition-duration = 100;
              transition-left-to-right = false;
            };
            modules = [
              "clock"
              "tray"
              "pulseaudio"
            ]
            ++ lib.optionals (osConfig.networking.hostName == "NateT480") [
              "battery"
            ];
          };

          "custom/waybar-mpris" =
            let
              wm = "${pkgs.waybar-mpris}/bin/waybar-mpris";
            in
            {
              # Media playback status
              return-type = "json";
              exec = "${wm} --position --autofocus --interpolate --order ARTIST:TITLE:POSITION";
              on-click = "${wm} --send toggle";
              on-click-right = "${wm} --send player-next";
              escape = true;
            };

          "pulseaudio" = {
            format = "{volume}%";
            format-bluetooth = "{volume}% <U+F294>";
            on-click = "kitty pulsemixer";
          };

          "clock" = {
            format = "{:%I:%M%p}";
            tooltip-format = "{:%Y-%m-%d}\n{calendar}";
            on-click = "swaync-client -t -sw";
          };

          "battery" = {
            format = "{icon}  {capacity}%";
            format-icons = [
              ""
              ""
              ""
              ""
              ""
            ];
          };

          "hyprland/workspaces" = {
            active-only = false;
            all-outputs = true;
            move-to-monitor = true;
          };
        };
      };

    };

}
