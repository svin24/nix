{pkgs, ...}: {
  programs.ghostty = {
    enable = false;
    package = pkgs.emptyDirectory;
    settings = {
      theme = "light:GitHub-Light-High-Contrast,dark:GitHub-Dark-High-Contrast";
      #font-size = 10;
      keybind = [
        "ctrl+h=goto_split:left"
        "ctrl+l=goto_split:right"
      ];
    };
  };

  programs.fastfetch = {
    enable = false;
    settings = {
      logo = {
        type = "small";
        padding = {
          right = 1;
        };
      };
      display = {
        size = {
          binaryPrefix = "si";
        };
        separator = "  ";
      };
      modules = [
        "title"
        "separator"
        "packages"
        "uptime"
        "disk"
        {
          type = "datetime";
          key = "Date";
          format = "{1}-{3}-{11}";
        }
        {
          type = "datetime";
          key = "Time";
          format = "{14}:{17}:{20}";
        }
      ];
    };
  };

  programs.yazi = {
    enable = true;
    settings = {
      opener = {
        edit = [
          {
            run = ''/usr/bin/nvim "$@"'';
            block = true;
          }
        ];
      };
    };
  };
}
