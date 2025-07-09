{ pkgs, ... }:
{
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
            run = ''${pkgs.neovim}/bin/nvim "$@"'';
            block = true;
          }
        ];
      };
    };
  };
}
