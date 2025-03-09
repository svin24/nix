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
    ripgrep
    wl-clipboard

    #Graphical
    qbittorrent
    krita
    backintime
    brave
    thunderbird
    haruna
    nextcloud-client
    unityhub
    alacritty
  ];
}
