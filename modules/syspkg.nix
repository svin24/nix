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
    htop
    direnv
    #findutils
    #busybox
    uutils-coreutils-noprefix
    tmux
    fd
    ripgrep
    wl-clipboard
  ];
}
