_: let
  profileExt = ''
    eval "$(ssh-agent -s)"
    ssh-add ~/.ssh/id_git
  '';
  sessionVar = {
    GOPATH = "$HOME/.go";
  };
in {
  programs = {
    bash = {
      enable = true;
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
}
