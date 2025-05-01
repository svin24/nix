{pkgs, ...}: {
  programs.kitty = {
    enable = true;
    package = pkgs.emptyDirectory;
    font = {
      package = pkgs.noto-fonts;
      name = "Noto Sans Mono";
      size = 10;
    };
    settings = {
      single_window_margin_width = 2;
      enable_audio_bell = false;
      term = "xterm-256color";
      remember_window_size = false;
    };
    extraConfig = ''
      color0 #181818
      color1 #f43841
      color2 #73d936
      color3 #ffdd33
      color4 #96a6c8
      color5 #9e95c7
      color6 #95a99f
      color7 #e4e4e4
      color8 #52494e
      color9 #ff4f58
      color10 #73d936
      color11 #ffdd33
      color12 #96a6c8
      color13 #afafd7
      color14 #95a99f
      color15 #f5f5f5
      background #181818
      selection_foreground #181818
      cursor #ffdd33
      cursor_text_color #ffffff
      foreground #e4e4e4
      selection_background #e4e4e4'';
  };
  programs.alacritty = {
    enable = true;
    package = pkgs.emptyDirectory;

    settings = {
      font = {
        size = 10.0;
        normal = {
          family = "Noto Sans Mono";
          style = "Regular";
        };
        bold = {
          family = "Noto Sans Mono";
          style = "Bold";
        };
        italic = {
          family = "Noto Sans Mono";
          style = "Italic";
        };
        bold_italic = {
          family = "Noto Sans Mono";
          style = "Bold Italic";
        };
      };

      cursor = {
        style.shape = "Beam";
        style.blinking = "On";
      };

      #terminal.shell.program = "/run/current-system/sw/bin/zsh";
      colors = {
        bright = {
          black = "#52494e";
          blue = "#96a6c8";
          cyan = "#95a99f";
          green = "#73d936";
          magenta = "#afafd7";
          red = "#ff4f58";
          white = "#f5f5f5";
          yellow = "#ffdd33";
        };
        cursor = {
          cursor = "#ffdd33";
          text = "#ffffff";
        };
        normal = {
          black = "#181818";
          blue = "#96a6c8";
          cyan = "#95a99f";
          green = "#73d936";
          magenta = "#9e95c7";
          red = "#f43841";
          white = "#e4e4e4";
          yellow = "#ffdd33";
        };
        primary = {
          background = "#181818";
          foreground = "#e4e4e4";
        };
        selection = {
          background = "#ffffff";
          text = "#52494e";
        };
      };

      env = {
        TERM = "xterm-256color";
      };

      window = {
        opacity = 1.0;
        padding = {
          x = 6;
          y = 2;
        };
        blur = false;
      };
    };
  };

  #programs.fastfetch = {
  #  enable = true;
  #  package = pkgs.emptyDirectory;
  #  settings = {
  #    logo = {
  #      type = "small";
  #      padding = {
  #        right = 1;
  #      };
  #    };
  #    display = {
  #      size = {
  #        binaryPrefix = "si";
  #      };
  #      separator = "  ";
  #    };
  #    modules = [
  #      "title"
  #      "separator"
  #      "packages"
  #      "uptime"
  #      "disk"
  #      {
  #        type = "datetime";
  #        key = "Date";
  #        format = "{1}-{3}-{11}";
  #      }
  #      {
  #        type = "datetime";
  #        key = "Time";
  #        format = "{14}:{17}:{20}";
  #      }
  #    ];
  #  };
  #};
  # konsole
  home.file.".local/share/konsole/gruber-darker.colorscheme".text = ''
    [General]
    Description=gruber-darker
    Opacity=1
    Wallpaper=

    [Background]
    Color=24,24,24

    [BackgroundIntense]
    Color=24,24,24

    [Foreground]
    Color=228,228,228

    [ForegroundIntense]
    Color=245,245,245

    [Color0]
    Color=24,24,24

    [Color1]
    Color=244,56,65

    [Color2Intense]
    Color=115,217,54

    [Color3Intense]
    Color=255,221,51

    [Color4Intense]
    Color=150,166,200

    [Color5Intense]
    Color=175,175,215

    [Color6Intense]
    Color=149,169,159

    [Color7Intense]
    Color=245,245,245

    [Color2]
    Color=115,217,54

    [Color3]
    Color=255,221,51

    [Color4]
    Color=150,166,200

    [Color5]
    Color=158,149,199

    [Color6]
    Color=149,169,159

    [Color7]
    Color=228,228,228

    [Color0Intense]
    Color=82,73,78

    [Color1Intense]
    Color=255,79,88
  '';
}
