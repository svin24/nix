{ pkgs, ... }:
{
  gtk = {
    enable = true;
    iconTheme = {
      name = "Breeze-Dark";
      package = pkgs.kdePackages.breeze-gtk;
    };
    theme = {
      name = "Breeze-Dark";
      package = pkgs.kdePackages.breeze-gtk;
    };
    cursorTheme = {
      name = "Vanilla-DMZ";
      package = pkgs.vanilla-dmz;
    };
  };

  qt = {
    enable = true;
    style.name = "Breeze-Dark";
    style.package = pkgs.kdePackages.breeze;
  };
}
