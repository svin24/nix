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
    ffmpeg
    yt-dlp
    psmisc
    htop
    direnv
    toybox
    busybox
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

    # used by neovim
    wl-clipboard
    gcc
    ripgrep
  ];
}
