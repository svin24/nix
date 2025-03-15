{
  config,
  pkgs,
  ...
}: {
  # global packages
  environment.systemPackages = [
    # General
    pkgs.fastfetch
    pkgs.cachix
    pkgs.wget
    #ffmpeg-full
    #yt-dlp
    pkgs.psmisc
    pkgs.usbutils
    pkgs.htop
    pkgs.direnv
    #findutils
    #busybox
    pkgs.uutils-coreutils-noprefix
    pkgs.tmux
    pkgs.fd
    pkgs.ripgrep
    pkgs.wl-clipboard
    pkgs.unzip
    pkgs.unrar
    pkgs.p7zip
    pkgs.nano
  ];
}
