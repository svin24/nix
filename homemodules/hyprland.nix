{ pkgs, ... }:
{
  imports = [
    ./waybar.nix
    ./ghostty.nix
    ./theming.nix
  ];
  xdg.portal.config = {
    hyprland = {
      default = [ "hyprland;gtk" ];
      #"org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
    };
  };
  wayland.windowManager.hyprland = {
    package = null;
    systemd.enable = false;
    enable = true;
    settings = {
      general = {
        gaps_in = 0;
        gaps_out = 0;
        border_size = 1;
        "col.active_border" = "rgb(224488)";
        "col.inactive_border" = "rgb(141414)";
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
        rounding = 0;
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
        "dbus-update-activation-environment --all --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
      ];

      env = [
        "XCURSOR_THEME,Vanilla-DMZ"
        #"QT_QPA_PLATFORMTHEME,KDE"
        #"QT_STYLE_OVERRIDE,Breeze"
        "XDG_SESSION_TYPE,wayland"
        "QT_QPA_PLATFORM,wayland"
        "QT_AUTO_SCREEN_SCALE_FACTOR,1"
        "QT_WAYLAND_DISABLE_WINDOWDECORATION,1"
        "CUR_TERMINAL,$terminal"
      ];

      "$nrun" = "${pkgs.bemenu}/bin/bemenu-run";
      "$drun" = "${pkgs.j4-dmenu-desktop}/bin/j4-dmenu-desktop --dmenu=\"${pkgs.bemenu}/bin/bemenu\"";
      "$emoji" = "~/.config/scripts/bemoji";
      "$terminal" = "${pkgs.ghostty}/bin/ghostty";
      "$fileManager" = "$terminal -e ${pkgs.yazi}/bin/yazi";
      "$screenshot" = "${pkgs.hyprshot}/bin/hyprshot -z -m region -o ~/Screenshots";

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
        ", XF86AudioRaiseVolume, exec, ${pkgs.wireplumber}/bin/wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, ${pkgs.wireplumber}/bin/wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioMute, exec, ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ", XF86AudioPlay, exec, ${pkgs.playerctl}/bin/playerctl play-pause"
        ", XF86AudioNext, exec, ${pkgs.playerctl}/bin/playerctl next"
        ", XF86AudioPrev, exec, ${pkgs.playerctl}/bin/playerctl previous"
        ", XF86audiostop, exec, ${pkgs.playerctl}/bin/playerctl stop"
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
        ",XF86MonBrightnessUP, exec, ${pkgs.brightnessctl}/bin/brightnessctl s 5%+"
        ",XF86MonBrightnessDown, exec, ${pkgs.brightnessctl}/bin/brightnessctl s 5%-"
      ];
    };
  };

  programs.hyprlock = {
    enable = true;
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
          font_family = "JetBrainsMono NF";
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
          font_family = "JetBrainsMono NF";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  services.mako = {
    enable = true;
    extraConfig = ''
      sort=-time
      default-timeout=5000
      font=JetBrainsMono NF 12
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

  programs.bemenu = {
    enable = true;
    settings = {
      i = true;
      c = true;
      single-instance = true;
      fork = true;
      H = 22;
      l = 10;
      W = 0.3;
      tf = "#FFFFFF";
      tb = "#224488";
      fb = "#224488";
      ff = "#FFFFFF";
      nb = "#141414";
      nf = "#888888";
      hb = "#FFFFFF";
      hf = "#141414";
      ab = "#141414";
      af = "#888888";
      cb = "#FFFFFF";
      fn = "JetBrainsMono NF 12";
    };
  };

  # additional packages
  home.packages = with pkgs; [
    hyprshot
    hyprpicker
    j4-dmenu-desktop
    bemenu
    ghostty
    waybar
    mako
    swaybg
    bluetuith
    vanilla-dmz
    nsxiv
    kdePackages.dolphin
    kdePackages.dolphin-plugins
  ];
}
