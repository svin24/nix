{ ... }:
{
  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -la";
      la = "ls -a";
      ".." = "cd ..";
      gs = "git status";
      gc = "git commit";
      gp = "git push";
      nixswitch = "sudo nh os switch";
      nixclean = "sudo nh clean all";
    };
    historyControl = [
      "ignoredups"
      "ignorespace"
    ];
  };
}
