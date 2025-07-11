{
  config,
  pkgs,
  ...
}:
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  imports = [
    #../../homemodules/theming.nix
    ../../homemodules/shell.nix
    ../../homemodules/termutils.nix
    ../../homemodules/helix.nix
    # ../../homemodules/hyprland.nix
    #../../homemodules/ghostty.nix
    ../../homemodules/vscode.nix
    ../../homemodules/konsole.nix
  ];

  nixpkgs.config.allowUnfree = true;
  home = {
    username = "john";
    homeDirectory = "/home/john";
    stateVersion = "25.05";

    packages = [ ];
    file = { };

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
