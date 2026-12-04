{
  self,
  inputs,
  config,
  pkgs,
  ...
}:
{

  flake.homeModules.hyprland =
    {
      lib,
      self',
      pkgs,
      osConfig,
      config,
      ...
    }:
    let
      hyprenable = osConfig.headless-check;
      highperf = osConfig.high-performance;
      hyprctl = "${pkgs.hyprland}/bin/hyprctl";
    in
    {

      imports = [
        self.homeModules.hypridle
        self.homeModules.hyprtoolkit
        self.homeModules.gammastep
        self.homeModules.wpaperd
        self.homeModules.walker
        self.homeModules.ironbar
        self.homeModules.swaync
        self.homeModules.walker
      ];

      services.hyprpolkitagent.enable = hyprenable;

      xdg.portal.enable = hyprenable;
      xdg.portal.extraPortals = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
      ];
      xdg.portal.config.hyprland.default = [
        "hyprland"
        "gtk"
      ];

      wayland.windowManager.hyprland =
        let

          mainMod = "SUPER";
        in
        {

          enable = hyprenable;

          # systemd service always in use
          systemd.enable = hyprenable;

          configType = "lua";
          portalPackage = pkgs.xdg-desktop-portal-hyprland;

          settings = {

            config = {

              general = {
                gaps_in = 2;
                gaps_out = 6;
                border_size = 2;
                layout = "master";
                allow_tearing = false;
              };

              ecosystem.no_update_news = true;
              xwayland.force_zero_scaling = true;

              input = {
                kb_layout = "us";
                follow_mouse = "follow";
                touchpad.natural_scroll = false;
                touchpad.disable_while_typing = true;
                sensitivity = "0";
              };

              animations.enabled = highperf;
              decoration = {
                # rounding = 15;
                # rounding_power = 2;
                shadow = {
                  enabled = highperf;
                  range = 4;
                  render_power = 3;
                  # color = "rgba(1a1a1aee)";
                };
                blur = {
                  enabled = highperf;
                  size = 1;
                  passes = 4;
                  special = highperf;
                  vibrancy = 0.1696;
                };

              };

              dwindle = {
                preserve_split = true;
                # no_gaps_when_only = 0;
                special_scale_factor = 0.9;
              };

              master = {
                mfact = 0.5;
              };

              scrolling = {
                focus_fit_method = 1;
                follow_min_visible = 0.8;
                column_width = 0.5;
              };

            };

            animation =
              let
                enabled = true;
                bezier = "default";
                speed = 0.5;
                style = "gnomed";
              in
              [
                {
                  inherit
                    enabled
                    bezier
                    speed
                    style
                    ;
                  leaf = "windows";
                }
                {
                  inherit
                    enabled
                    bezier
                    speed
                    style
                    ;
                  leaf = "windowsIn";
                }
                {
                  inherit enabled bezier speed;
                  leaf = "windowsMove";
                  style = "slide";
                }
                {
                  inherit enabled bezier speed;
                  leaf = "border";
                }
                {
                  inherit enabled bezier speed;
                  leaf = "borderangle";
                }
                {
                  inherit enabled bezier speed;
                  leaf = "fade";
                }
                {
                  inherit enabled bezier speed;
                  leaf = "workspaces";
                  style = "fade";
                }
                # {
                #   inherit enabled bezier speed;
                #   leaf = "specialWorkspaceIn";
                #   style = "fade";
                # }
                # {
                #   inherit enabled bezier speed;
                #   leaf = "specialWorkspaceOut";
                #   style = "fade";
                # }
              ];

            window_rule = [
              {
                match.initial_class = "^(steam_app_*)$";
                tag = "game";
              }

              {
                match.title = "^(Unlock Database - KeePassXC)";
                float = true;
              }

              {
                match = {
                  initial_title = "^(emacs-everywhere)";
                };
                float = true;
              }

              {
                match = {
                  initial_title = "^(Open Files)";
                };
                float = true;
              }

              {
                match = {
                  class = "^(org.kde.keditfiletype)";
                };
                float = true;
              }

              {
                match = {
                  title = "^(KeePassXC - Passkey credentials)";
                };
                float = true;
              }

              {
                match = {
                  class = "^(rofi)";
                };
                float = true;
                no_anim = true;
              }

              {
                match = {
                  class = "^(vesktop)";
                };
                workspace = "special:discord";
                no_initial_focus = true;
              }

              {
                match = {
                  class = "^(bemenu)";
                };
                no_anim = true;
              }

              {
                match = {
                  title = "(Wine System Tray)";
                };
                workspace = "special:hidden";
              }

              {
                match.title = "Wine System Tray)";
                no_initial_focus = true;
              }

              {
                match = {
                  title = "(Wine System Tray)";
                };
                suppress_event = "activateFocus";
              }

              {
                match = {
                  class = "^(*)$";
                  title = "^(*)$";
                };
                idle_inhibit = "fullscreen";
              }

              {
                match = {
                  fullscreen = 1;
                };
                idle_inhibit = "fullscreen";
              }

              {
                match = {
                  tag = "game";
                };
                fullscreen = true;
              }

              {
                match = {
                  modal = true;
                };
                float = true;
              }

              {
                match = {
                  title = "^(Picture-in-Picture)";
                };
                fullscreen = true;
                monitor = "HDMI-A-1";
              }

              {
                match = {
                  title = "^(darktable - darkroom preview)";
                };
                monitor = "HDMI-A-1";
                fullscreen = true;
              }
            ];

            # TODO convert to lua
            # layerrule = [
            #   "match:namespace waybar, blur on, ignore_alpha 0"
            #   "match:namespace noctalia-background.*$, blur on, ignore_alpha 0.5, blur_popups on"
            #   "match:namespace noctalia-notifications.*$, blur on, ignore_alpha 0.5"
            #   "match:namespace notifications, blur on, ignore_alpha 0"
            # ];

            # TODO cleaner bind declares with a nix function
            # start of binds
            bind =
              let
                lua = lib.generators.mkLuaInline;
              in
              [
                # Management

                ## Session
                {
                  # close active window
                  _args = [
                    "${mainMod} + SHIFT + Q"
                    (lua "hl.dsp.window.close()")
                  ];
                }
                {
                  # exit hyprland
                  _args = [
                    "${mainMod} + SHIFT + ALT + CTRL + Q"
                    (lua "hl.dsp.exit()")
                  ];
                }

                ## Window
                {
                  # toggle floating
                  _args = [
                    "${mainMod} + F"
                    (lua "hl.dsp.window.float({ action = \"toggle\" })")
                  ];
                }

                {
                  # pseudotiling, keep floating size in tiled sections
                  _args = [
                    "${mainMod} + P"
                    (lua "hl.dsp.window.pseudo()")
                  ];
                }

                {
                  # maximize active window
                  _args = [
                    "${mainMod} + M"
                    (lua "hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"toggle\" })")
                  ];
                }

                {
                  # fullscreen active window
                  _args = [
                    "${mainMod} + SHIFT + M"
                    (lua "hl.dsp.window.fullscreen({ mode = \"fullscreen\", action = \"toggle\" })")
                  ];
                }

                ## vim motions for focus
                {
                  _args = [
                    "${mainMod} + h"
                    (lua "hl.dsp.focus({ direction = \"left\" })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + j"
                    (lua "hl.dsp.focus({ direction = \"down\" })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + k"
                    (lua "hl.dsp.focus({ direction = \"up\" })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + l"
                    (lua "hl.dsp.focus({ direction = \"right\" })")
                  ];
                }
                ## vim motion for moving
                {
                  _args = [
                    "${mainMod} + SHIFT + h"
                    (lua "hl.dsp.window.move({ direction = \"left\" })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + j"
                    (lua "hl.dsp.window.move({ direction = \"down\" })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + k"
                    (lua "hl.dsp.window.move({ direction = \"up\" })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + l"
                    (lua "hl.dsp.window.move({ direction = \"right\" })")
                  ];
                }

                # Workspaces
                ## Switching
                {
                  _args = [
                    "${mainMod} + 1"
                    (lua "hl.dsp.focus({ workspace = 1, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 2"
                    (lua "hl.dsp.focus({ workspace = 2, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 3"
                    (lua "hl.dsp.focus({ workspace = 3, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 4"
                    (lua "hl.dsp.focus({ workspace = 4, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 5"
                    (lua "hl.dsp.focus({ workspace = 5, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 6"
                    (lua "hl.dsp.focus({ workspace = 6, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 7"
                    (lua "hl.dsp.focus({ workspace = 7, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 8"
                    (lua "hl.dsp.focus({ workspace = 8, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 9"
                    (lua "hl.dsp.focus({ workspace = 9, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + 0"
                    (lua "hl.dsp.focus({ workspace = 10, on_current_monitor = true })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + S"
                    (lua "hl.dsp.workspace.toggle_special(\"music\")")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + D"
                    (lua "hl.dsp.workspace.toggle_special(\"discord\")")
                  ];
                }

                ## Move to workspace
                {
                  _args = [
                    "${mainMod} + SHIFT + 1"
                    (lua "hl.dsp.window.move({ workspace = 1, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 2"
                    (lua "hl.dsp.window.move({ workspace = 2, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 3"
                    (lua "hl.dsp.window.move({ workspace = 3, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 4"
                    (lua "hl.dsp.window.move({ workspace = 4, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 5"
                    (lua "hl.dsp.window.move({ workspace = 5, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 6"
                    (lua "hl.dsp.window.move({ workspace = 6, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 7"
                    (lua "hl.dsp.window.move({ workspace = 7, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 8"
                    (lua "hl.dsp.window.move({ workspace = 8, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 9"
                    (lua "hl.dsp.window.move({ workspace = 9, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + 0"
                    (lua "hl.dsp.window.move({ workspace = 10, follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + S"
                    (lua "hl.dsp.window.move({ workspace = \"special:music\", follow = false })")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + D"
                    (lua "hl.dsp.window.move({ workspace = \"special:discord\", follow = false })")
                  ];
                }

                # Opening apps
                {
                  _args = [
                    "${mainMod} + return"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.ghostty}\")")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + E"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.wlr-which-key}\")")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + R"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.walker}\")")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + T"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.walker} -m windows\")")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + SHIFT + E"
                    (lua "hl.dsp.exec_cmd(\"${pkgs.emacs}/bin/emacsclient --eval '(emacs-everywhere)'\")")
                  ];
                }

                ## Playback
                {
                  _args = [
                    "XF86AudioPlay"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.mpc} toggle\")")
                  ];
                }
                {
                  _args = [
                    "XF86AudioNext"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.mpc} next\")")
                  ];
                }
                {
                  _args = [
                    "XF86AudioPrev"
                    (lua "hl.dsp.exec_cmd(\"${lib.getExe pkgs.mpc} prev\")")
                  ];
                }
                {
                  _args = [
                    "XF86AudioRaiseVolume"
                    (lua "hl.dsp.exec_cmd(\"${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+\")")
                  ];
                }
                {
                  _args = [
                    "XF86AudioLowerVolume"
                    (lua "hl.dsp.exec_cmd(\"${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-\")")
                  ];
                }
                {
                  _args = [
                    "XF86AudioMute"
                    (lua "hl.dsp.exec_cmd(\"${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle\")")
                  ];
                }

                # repeating on hold
                {
                  _args = [
                    "${mainMod} + CTRL + h"
                    (lua "hl.dsp.window.resize({ x = -40, y = 0, relative = true})")
                    (lua "{ repeating = true }")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + CTRL + l"
                    (lua "hl.dsp.window.resize({ x = 40, y = 0, relative = true})")
                    (lua "{ repeating = true }")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + CTRL + k"
                    (lua "hl.dsp.window.resize({ x = 0, y = -40, relative = true})")
                    (lua "{ repeating = true }")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + CTRL + j"
                    (lua "hl.dsp.window.resize({ x = 0, y = 40, relative = true})")
                    (lua "{ repeating = true }")
                  ];
                }

                ## mouse resizing, moving
                {
                  _args = [
                    "${mainMod} + mouse:273"
                    (lua "hl.dsp.window.resize()")
                  ];
                }
                {
                  _args = [
                    "${mainMod} + mouse:272"
                    (lua "hl.dsp.window.drag()")
                  ];
                }

              ];
            # end of binds

          };
        };

    };

}
