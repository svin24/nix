{ pkgs, ... }:
{
  programs.fastfetch = {
    enable = true;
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
