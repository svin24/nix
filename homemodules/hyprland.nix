{pkgs, ...}: {
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "gruber-darker";
      keybind = [
        "ctrl+h=goto_split:left"
        "ctrl+l=goto_split:right"
      ];
      gtk-single-instance = true;
    };
  };
  xdg.portal.config = {
    hyprland = {
      default = [
        "kde"
      ];
    };
  };
  wayland.windowManager.hyprland = {
    package = null;
    systemd.enable = false;
    enable = true;
    settings = {
      general = {
        gaps_in = 2;
        gaps_out = 2;
        border_size = 1;
        "col.active_border" = "rgb(f5f5f5)";
        resize_on_border = false;
        layout = "master";
        allow_tearing = true;
      };

      input = {
        kb_layout = "us,gr";
        kb_options = "grp:alt_shift_toggle";
        follow_mouse = 1;
        touchpad.natural_scroll = true;
        sensitivity = 0;
      };

      decoration = {
        rounding = 3;
        blur.enabled = true;
        shadow.enabled = true;
      };

      animations.enabled = true;

      master = {
        new_status = "master";
        new_on_top = true;
      };

      gestures.workspace_swipe = true;
      misc = {
        force_default_wallpaper = 1;
        disable_hyprland_logo = true;
      };

      monitor = [
        "eDP-1, 1920x1080, 0x0, 1.0"
      ];

      exec-once = [
        "systemctl --user start hyprpolkitagent"
        "hypridle"
        "mako"
        "waybar"
        "swaybg -m fill -i ~/Nextcloud/Wallpapers/Games/1631190152387.jpg"
      ];

      env = [
        "XCURSOR_THEME,Vanilla-DMZ"
        "QT_QPA_PLATFORMTHEME,KDE"
        "QT_STYLE_OVERRIDE,Breeze"
        "XDG_SESSION_TYPE,wayland"
        "QT_QPA_PLATFORM,wayland"
        "QT_AUTO_SCREEN_SCALE_FACTOR,1"
        "QT_WAYLAND_DISABLE_WINDOWDECORATION,1"
        "CUR_TERMINAL,$terminal"
      ];

      "$nrun" = "rofi -show run";
      "$drun" = "rofi -show drun";
      "$emoji" = "~/.config/scripts/bemoji";
      "$terminal" = "${pkgs.ghostty}/bin/ghostty";
      "$fileManager" = "$terminal -e lf";
      "$screenshot" = "hyprshot -z -m region -o ~/Screenshots";

      windowrule = [
        "suppressevent maximize, class:.*"
        "nofocus,class:^$,title:^$,xwayland:1,floating:1,fullscreen:0,pinned:0"
        "float,class:^(nm-connection-editor)$"
        "float,class:^(NetworkTUI)$"
        "float,title:^(Copying * — Dolphin)$"
        "float,title:^(Moving — Dolphin)$"
        "float,title:^(nmtui)$"
        "float,class:^(blueman-manager)$"
        "float,class:^(org.freedesktop.impl.portal.desktop.kde)$"
        "float,class:^(pavucontrol-qt)$"
        "immediate, class:^(steam_app_.*)$"
      ];

      layerrule = [
        "noanim, menu"
        "noanim, rofi"
        "noanim, waybar"
      ];

      "$mainMod" = "SUPER";
      "$changeLang" = "SHIFT ALT_R";

      bind = [
        "$mainMod, Return, exec, $terminal"
        "$mainMod, Q, killactive,"
        "$mainMod, R, exec, $nrun"
        "$mainMod, E, exec, $emoji"
        "$mainMod SHIFT, R, exec, $drun"
        "$mainMod CTRL SHIFT, M, exit,"
        "$mainMod, M, exec, $fileManager"
        "$mainMod, F, togglefloating"
        "$mainMod SHIFT, F, fullscreen"
        "$mainMod SHIFT, P, pseudo,"
        "$mainMod SHIFT, J, togglesplit,"
        ", Print, exec, $screenshot"
        "$mainMod CTRL SHIFT, L, exec, hyprlock"
        "$mainMod, H, movefocus, l"
        "$mainMod, L, movefocus, r"
        "$mainMod, K, movefocus, u"
        "$mainMod, J, movefocus, d"
        "$mainMod SHIFT, H, movewindow, l"
        "$mainMod SHIFT, L, movewindow, r"
        "$mainMod SHIFT, K, movewindow, u"
        "$mainMod SHIFT, J, movewindow, d"
        ",XF86MonBrightnessUP, exec, brightnessctl s 5%+"
        ",XF86MonBrightnessDown, exec, brightnessctl s 5%-"
        ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ", XF86AudioPlay, exec, playerctl play-pause"
        ", XF86AudioNext, exec, playerctl next"
        ", XF86AudioPrev, exec, playerctl previous"
        ", XF86audiostop, exec, playerctl stop"
        # Switch workspaces with mainMod + [0-9]
        "$mainMod, 1, workspace, 1"
        "$mainMod, 2, workspace, 2"
        "$mainMod, 3, workspace, 3"
        "$mainMod, 4, workspace, 4"
        "$mainMod, 5, workspace, 5"
        "$mainMod, 6, workspace, 6"
        "$mainMod, 7, workspace, 7"
        "$mainMod, 8, workspace, 8"
        "$mainMod, 9, workspace, 9"
        "$mainMod, 0, workspace, 10"
        # Move active window to a workspace with mainMod + SHIFT + [0-9]
        "$mainMod SHIFT, 1, movetoworkspace, 1"
        "$mainMod SHIFT, 2, movetoworkspace, 2"
        "$mainMod SHIFT, 3, movetoworkspace, 3"
        "$mainMod SHIFT, 4, movetoworkspace, 4"
        "$mainMod SHIFT, 5, movetoworkspace, 5"
        "$mainMod SHIFT, 6, movetoworkspace, 6"
        "$mainMod SHIFT, 7, movetoworkspace, 7"
        "$mainMod SHIFT, 8, movetoworkspace, 8"
        "$mainMod SHIFT, 9, movetoworkspace, 9"
        "$mainMod SHIFT, 0, movetoworkspace, 10"
        # Special workspace (scratchpad)
        "$mainMod, S, togglespecialworkspace, magic"
        "$mainMod SHIFT, S, movetoworkspace, special:magic"
        # Scroll through existing workspaces with mainMod + scroll
        "$mainMod, mouse_down, workspace, e+1"
        "$mainMod, mouse_up, workspace, e-1"
        # Scroll through workspaces with mainmod+ctrl+arrow keys, move and scroll through workspace with mainmod+shift+ctrl
        "$mainMod CTRL, right, workspace, e+1"
        "$mainMod CTRL, left, workspace, e-1"
        "$mainMod SHIFT CTRL, right, movetoworkspace, e+1"
        "$mainMod SHIFT CTRL, left, movetoworkspace, e-1"
      ];

      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
        "$mainMod SHIFT, mouse:272, resizewindow"
      ];

      bindel = [
        ",XF86MonBrightnessUP, exec, brightnessctl s 5%+"
        ",XF86MonBrightnessDown, exec, brightnessctl s 5%-"
      ];
    };
  };

  programs.hyprlock = {
    enable = true;
    package = null;
    settings = {
      background = [
        {
          path = "screenshot";
          blur_passes = 3;
          blur_size = 3;
          noise = 0.0117;
          contrast = 0.8916;
          brightness = 0.5;
          vibrancy = 0.1696;
          vibrancy_darkness = 0.5;
        }
      ];

      input-field = [
        {
          size = "200, 50";
          outline_thickness = 3;
          dots_size = 0.33;
          dots_spacing = 0.15;
          dots_center = false;
          dots_rounding = 1;
          rounding = 3;
          outer_color = "rgb(52494e)";
          inner_color = "rgb(181818)";
          font_color = "rgb(f5f5f5)";
          fade_on_empty = false;
          fade_timeout = 1000;
          placeholder_text = "<b>Input Password...</b>";
          hide_input = false;
          check_color = "rgb(ffdd33)";
          fail_color = "rgb(f43841)";
          fail_text = "<b>$FAIL ($ATTEMPTS)</b>";
          fail_transition = 500;
          capslock_color = -1;
          numlock_color = -1;
          bothlock_color = -1;
          invert_numlock = false;
          font_size = 16;
          font_family = "Noto Sans";
          position = "0, -20";
          halign = "center";
          valign = "center";
        }
      ];

      label = [
        {
          text = "cmd[update:1000] echo \"<span>$(date \"+%A %d/%m %H:%M\")</span>\"";
          color = "rgb(f5f5f5)";
          font_size = 25;
          font_family = "Noto Sans";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  services.mako = {
    enable = true;
    package = pkgs.emptyDirectory;
    extraConfig = ''
      sort=-time
      default-timeout=5000
      font=Noto Sans Mono 11
      layer=overlay
      anchor=top-right
      background-color=#181818
      text-color=#f5f5f5
      border-color=#f5f5f5
      border-size=1

      [urgency=low]
      border-color=#73d936
      default-timeout=0

      [urgency=high]
      border-color=#f43841
      default-timeout=0
    '';
  };
  programs.waybar = {
    enable = true;
    package = pkgs.emptyDirectory;
    settings = {
      mainBar = {
        layer = "top";
        position = "bottom";
        height = 26;

        modules-left = [
          "hyprland/workspaces"
          "hyprland/window"
        ];
        modules-center = [];
        modules-right = [
          "network"
          "hyprland/language"
          "backlight"
          "pulseaudio"
          "power-profiles-daemon"
          "idle_inhibitor"
          "battery"
          "clock"
          "tray"
        ];

        "hyprland/workspaces" = {
          format = "{id}";
        };

        "hyprland/window" = {
          format = "{}";
          "max-length" = 150;
        };

        tray = {
          "icon-size" = 16;
          spacing = 8;
        };

        clock = {
          format = "{:%d/%m %H:%M}";
          interval = 30;
          "tooltip-format" = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            "mode-mon-col" = 3;
            "weeks-pos" = "right";
            "on-scroll" = 1;
            "on-click-right" = "mode";
            format = {
              months = "<span>{}</span>";
              days = "<span>{}</span>";
              weeks = "<span>W{}</span>";
              weekdays = "<span>{}</span>";
              today = "<span color='#f43841'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            "on-click-right" = "mode";
            "on-click-forward" = "tz_up";
            "on-click-backward" = "tz_down";
            "on-scroll-up" = "shift_up";
            "on-scroll-down" = "shift_down";
          };
        };

        "power-profiles-daemon" = {
          format = "{icon}";
          "format-icons" = {
            default = "DEF";
            performance = "PWR";
            balanced = "BAL";
            "power-saver" = "SAV";
          };
        };

        "idle_inhibitor" = {
          format = "IDLE:{icon}";
          "format-icons" = {
            activated = "OFF";
            deactivated = "ON";
          };
          tooltip = true;
          "tooltip-format-activated" = "Idle block Activated ";
          "tooltip-format-deactivated" = "Idle block Deactivated ";
        };

        battery = {
          format = "BAT:{capacity}%";
          states = {
            warning = 30;
            critical = 10;
          };
          "format-full" = "BAT:FULL";
          "format-charging" = "CHARGE:{capacity}%";
          "format-icons" = ["" "" "" "" ""];
          tooltip = true;
          "tooltip-format" = "Power draw: {power}W, Time: {time}, Health: {health}%";
          "tooltip-format-full" = "Fully charged ";
          interval = 30;
        };

        network = {
          "format-ethernet" = "ETH";
          "format-wifi" = "WIFI:{signalStrength}%";
          "format-disconnected" = "NO NET";
          "on-click" = "$CUR_TERMINAL -e nmtui";
          "tooltip-format" = "{ifname} via {gwaddr}";
          "tooltip-format-wifi" = "{essid} ({signalStrength}%) ";
          "tooltip-format-ethernet" = "{ifname} ";
          "tooltip-format-disconnected" = "Disconnected ";
        };

        backlight = {
          format = "DIS:{percent}%";
          "format-icons" = ["" ""];
          tooltip = false;
          interval = 60;
        };

        pulseaudio = {
          format = "SND:{volume}%";
          "format-bluetooth" = "SND:{volume}%";
          "format-muted" = "NO SND";
          "format-icons" = {
            default = ["" ""];
          };
          "on-click" = "pavucontrol-qt";
          "on-click-middle" = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        "hyprland/language" = {
          format = "KEY:{}";
          "format-en" = "EN";
          "format-gr" = "GR";
          tooltip = false;
        };
      };
    };
    style = ''

       * {
       	font-family: "Noto Sans Mono";
       	font-size: 10pt;
       }

       .modules-left {
       /*	background-color: #181818;*/
       }


       .modules-right {
       /*	background-color: #181818;*/
       }

       #workspaces {
       }

       #workspaces button {
       	padding: 0px 6px 0px 6px;
       	color: #f5f5f5;
       	background-color: #181818;
       	border-radius: 0;
       }


       #workspaces button.active {
       	border-top: 1px solid #181818;
       	border-right: 1px solid #181818;
       	border-left: 1px solid #181818;
       	border-bottom: 2px solid #f5f5f5;
       	color: #f5f5f5;
       	border-radius: 0;
       }

       #workspaces button:hover {
       	border-top: 1px dotted #181818;
       	border-right: 1px dotted #181818;
       	border-left: 1px dotted #181818;
       	border-bottom: 2px dotted #f5f5f5;
       	border-radius: 0;
       }

       #window {
       	color: #f5f5f5;
       	background-color: inherit;
       	padding: 0px 0px 0px 6px;
       }

       window#waybar {
       	background-color: #181818;
       }

       window#waybar.empty {
       	background-color: #181818;
       }

       /* weird padding rules */
       #backlight,
       #battery,
       #pulseaudio,
       #idle_inhibitor,
       #language,
       #network,
       #clock,
       #power-profiles-daemon{
       	padding: 0px 6px 0px 6px;
       	color: #f5f5f5;
       	background-color: #181818
       }
       #tray {
       	padding: 0px 0px 0px 6px;
       	background-color: #181818
       }

       #pulseaudio.bluetooth {
       	color: #73d836;
       }

       #battery.full{
       	color: #73d836;
       }

       #battery.warning {
       	color: #ffdd33;
       }

       #battery.critical {
       	color: #f43841;
       }

       #network.disconnected {
       	color: #f43841;
      }

      #idle_inhibitor.activated {
      	color: #f43841;
      }

      #power-profiles-daemon.performance {
      	color: #ffdd33;
      }

      #power-profiles-daemon.power-saver {
      	color: #73d936;
      }

      #pulseaudio.muted {
      	color: #f43841;
      }
    '';
  };

  programs.lf = {
    enable = true;
    settings = {
      preview = true;
      hidden = true;
      #drawbox = true;
      #icons = true;
      ignorecase = true;
    };
    extraConfig = let
      previewer = pkgs.writeShellScriptBin "pv.sh" ''
        file=$1
        w=$2
        h=$3
        x=$4
        y=$5

        if [[ "$( ${pkgs.file}/bin/file -Lb --mime-type "$file")" =~ ^image ]]; then
            kitty +kitten icat --silent --stdin no --transfer-mode file --place "''${w}x''${h}@''${x}x''${y}" "$file" < /dev/null > /dev/tty
            exit 1
        fi

        ${pkgs.pistol}/bin/pistol "$file"
      '';
      cleaner = pkgs.writeShellScriptBin "clean.sh" ''
        kitty +kitten icat --clear --stdin no --silent --transfer-mode file < /dev/null > /dev/tty
      '';
    in ''
      set cleaner ${cleaner}/bin/clean.sh
      set previewer ${previewer}/bin/pv.sh
    '';
  };
}
