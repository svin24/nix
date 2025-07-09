{ pkgs, ... }:
{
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
}
