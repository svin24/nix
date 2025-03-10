{
  config,
  pkgs,
  ...
}: let
  profileExt = ''
    eval "$(ssh-agent -s)"
    ssh-add ~/.ssh/id_git
  '';
  sessionVar = {
    GOPATH = "$HOME/.go";
  };
in {
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  imports = [
    #../../homemodules/hyprland.nix
    #../../homemodules/wmExtras.nix
    ../../homemodules/prog.nix
    ../../homemodules/helix.nix
    ../../homemodules/alacritty.nix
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

    bash = {
      enable = false;
      profileExtra = profileExt;
      sessionVariables = sessionVar;
    };

    zsh = {
      enable = true;
      autocd = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      profileExtra = profileExt;
      sessionVariables = sessionVar;
    };
  };

  gtk = {
    enable = true;
    iconTheme = {
      name = "Breeze";
      package = pkgs.kdePackages.breeze-gtk;
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
