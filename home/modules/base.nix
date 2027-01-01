{ pkgs, ... }:
{
  imports = [
    ./devenv.nix
    ./ncro.nix
  ];

  home = {
    username = "john";
    homeDirectory = "/home/john";
    stateVersion = "25.05";
    file = { };
    sessionVariables = { };
    packages = with pkgs; [
      cachix
      nil
      nixfmt
      gh
    ];
  };

  manual.manpages.enable = true;
  news.display = "silent";
  programs.home-manager.enable = true;
  programs.nh.enable = true;
}
