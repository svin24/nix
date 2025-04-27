{ pkgs, ... }:
let
  sessionVar = {
    GOPATH = "$HOME/.go";
    NIXPKGS_ALLOW_UNFREE = "1";
  };
in
{
  home = {
    sessionPath = [
      "$HOME/.go/bin/"
      "$HOME/.local/bin"
      #"$HOME/bin"
      "/home/john/.deno/bin"
      "$HOME/.cargo/bin"
      "$HOME/.bun/bin"
      "$HOME/.npm-global/bin"
      "/var/lib/flatpak/exports/bin"
      "$HOME/.local/share/nvim/mason/bin"
    ];
    shellAliases = {
      vim = "nvim";
      ls = "ls --color=auto";
    };
  };

  programs = {
    bash = {
      enable = true;
      package = pkgs.emptyDirectory;
      profileExtra = ''
        eval "$(ssh-agent -s)"
        ssh-add ~/.ssh/id_git
      '';
      sessionVariables = sessionVar;
      bashrcExtra = ''
        # Custom prompt
        PS1='\[\e[32m\]\u@\h\[\e[0m\]:\[\e[94m\]\w\[\e[0m\]\$ '
      '';
    };

    zsh = {
      enable = true;
      package = pkgs.emptyDirectory;
      autocd = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      profileExtra = ''
        eval "$(ssh-agent -s)"
        ssh-add ~/.ssh/id_git
      '';
      initContent = ''
        autoload -U promptinit && promptinit && prompt suse && setopt prompt_sp
      '';
      sessionVariables = sessionVar;
    };
  };
}
