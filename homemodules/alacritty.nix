_: {
  programs.alacritty.enable = true;
  programs.alacritty.settings = {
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

    terminal.shell.program = "/run/current-system/sw/bin/zsh";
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
        cursor = "#ffffff";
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
}
