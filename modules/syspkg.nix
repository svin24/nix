{
  config,
  pkgs,
  ...
}: {
  # global packages
  environment.systemPackages = with pkgs; [
    # General
    fastfetch
    cachix
    wget
    #ffmpeg-full
    #yt-dlp
    psmisc
    usbutils
    htop
    direnv
    #findutils
    #busybox
    uutils-coreutils-noprefix
    tmux
    fd
    ripgrep
    wl-clipboard
    unzip
    unrar
    p7zip
    nano #just in case
  ];
}
