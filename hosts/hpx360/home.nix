{
  config,
  pkgs,
  ...
}: {
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  imports = [
    #../../homemodules/hyprland.nix
    #../../homemodules/wmExtras.nix
    ../../homemodules/helix.nix
    ../../homemodules/alacritty.nix
    ../../homemodules/prog.nix
  ];
  nixpkgs.config.allowUnfree = true;
  home = {
    username = "john";
    homeDirectory = "/home/john";
    stateVersion = "25.05";

    packages = [];
    file = {};
    sessionVariables = {};
  };

  programs = {
    git = {
      package = pkgs.gitAndTools.gitFull;
      enable = true;
      userName = "svin24";
      userEmail = "svin.mail.24@gmail.com";
    };
    bash = {
      enable = true;
      shellAliases = {
        ll = "ls -l";
        #vim = "nvim";
        #    nixt = "sudo nixos-rebuild test --flake $HOME/nixos/";
        #    nixs = "sudo nixos-rebuild switch --flake $HOME/nixos/";
        #    nixf = "nix flake update $HOME/nixos";
      };
      profileExtra = ''
        eval "$(ssh-agent -s)"
        ssh-add ~/.ssh/id_git '';
      sessionVariables = {
        GOPATH = "$HOME/.go";
      };
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
