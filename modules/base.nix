{pkgs, ...}: {
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-emoji
    noto-fonts-extra
    liberation_ttf
    fira-code
    fira-code-symbols
    inter-nerdfont
    nerd-fonts.ubuntu-sans
    nerd-fonts.ubuntu-mono
    nerd-fonts.noto
    ibm-plex
    cascadia-code
  ];

  programs = {
    # basic programs
    adb.enable = true;
    #zsh.enable = true;
    obs-studio.enable = true;
    kdeconnect.enable = true;
    nano.enable = false;
  };

  # user base
  #users.defaultUserShell = pkgs.zsh;
}
