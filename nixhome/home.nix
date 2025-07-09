{
  self,
  pkgs,
  #nixgl,
  ...
}:
{
  #nixGL = {
  #  inherit (nixgl) packages;
  #  defaultWrapper = "mesa";
  #  installScripts = ["mesa"];
  #  vulkan.enable = true;
  #};

  imports = [
    # Non Nix Home shell configuration
    ./shell.nix

    # other things
    ../homemodules/helix.nix
    ../homemodules/termutils.nix
    # ../homemodules/hyprland.nix
  ];
  home = {
    username = "john";
    homeDirectory = "/home/john";
    stateVersion = "25.05";
    file = { };
    sessionVariables = { };

    packages = with pkgs; [
      devenv
      bluetuith
      nixd
      nixfmt-rfc-style
    ];

    # Theme configuration
  };
  manual.manpages.enable = true;
  news.display = "silent";
  nixpkgs.config.allowUnfree = true;
  programs.home-manager.enable = true;
  programs.nh.enable = true;
}
