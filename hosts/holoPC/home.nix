{
  config,
  pkgs,
  ...
}: {
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  imports = [
    ../../homemodules/theming.nix
    ../../homemodules/shells.nix
    #../../homemodules/hyprland.nix
    #../../homemodules/wmExtras.nix
    ../../homemodules/prog.nix
    ../../homemodules/games.nix
    ../../homemodules/helix.nix
    #../../homemodules/alacritty.nix
    ../../homemodules/kitty.nix
    ../../homemodules/obs.nix
  ];

  nixpkgs.config.allowUnfree = true;
  home = {
    username = "john";
    homeDirectory = "/home/john";
    stateVersion = "25.05";

    packages = [];
    file = {};

    shellAliases = {
      ll = "ls -l";
    };
    shell.enableShellIntegration = true;
  };

  programs = {
    git = {
      package = pkgs.gitAndTools.gitFull;
      enable = true;
      userName = "svin24";
      userEmail = "svin.mail.24@gmail.com";
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
