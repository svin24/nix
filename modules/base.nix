{pkgs, ...}: {
  programs = {
    # basic programs
    adb.enable = true;
    zsh.enable = true;
  };

  # user base
  users.defaultUserShell = pkgs.zsh;
}
