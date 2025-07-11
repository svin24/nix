{ ... }:
{
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "Dark+";
      font-size = 12;
      keybind = [
        "ctrl+h=goto_split:left"
        "ctrl+l=goto_split:right"
      ];
    };
  };
}
