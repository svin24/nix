{ ... }:
{
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "Dark Modern";
      #font-size = 10;
      keybind = [
        "ctrl+h=goto_split:left"
        "ctrl+l=goto_split:right"
      ];
    };
  };
}
