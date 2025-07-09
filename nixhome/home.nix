{
  self,
  config,
  pkgs,
  #nixgl,
  lib,
  source,
  ...
}: {
  #nixGL = {
  #  inherit (nixgl) packages;
  #  defaultWrapper = "mesa";
  #  installScripts = ["mesa"];
  #  vulkan.enable = true;
  #};

  imports = [
    "${source}/helix.nix"
    "${source}/shell.nix"
    "${source}/term.nix"
    # "${source}/hyprland.nix"
  ];
  home = {
    username = "john";
    homeDirectory = "/home/john";
    stateVersion = "25.05";
    file = {};
    sessionVariables = {};

    packages = with pkgs; [
      devenv
      bluetuith
    ];

    # Theme configuration
  };
  manual.manpages.enable = true;
  news.display = "silent";
  nixpkgs.config.allowUnfree = true;
  programs.home-manager.enable = true;
  programs.nh.enable = true;
}
