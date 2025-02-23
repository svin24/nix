{
  config,
  pkgs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    # General
    fastfetch
    cachix
    wget
    ffmpeg-full
    yt-dlp
    #psmisc
    htop
    direnv
    #findutils
    #busybox
    uutils-coreutils-noprefix
    tmux
    fd

    #Graphical
    qbittorrent
    krita
    backintime
    brave
    thunderbird
    haruna
    nextcloud-client
    unityhub
    #android-studio-full

    # used by neovim
    wl-clipboard
    gcc
    ripgrep
  ];
}
