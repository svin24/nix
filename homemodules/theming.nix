{pkgs, ...}: {
  #gtk = {
  #  enable = true;
  #  iconTheme = {
  #    name = "Breeze";
  #    package = pkgs.kdePackages.breeze-gtk;
  #  };
  #  theme = {
  #    name = "Breeze";
  #    package = pkgs.kdePackages.breeze-gtk;
  #  };
  #};

  qt = {
    enable = true;
    style.name = "Breeze";
    style.package = pkgs.kdePackages.breeze;
  };
}
