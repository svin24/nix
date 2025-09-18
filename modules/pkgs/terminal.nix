{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    # terminal
    ffmpeg-full
    yt-dlp
    cachix
    wget
    psmisc
    usbutils
    htop
    direnv
    tmux
    fd
    ripgrep
    wl-clipboard
    tree
    pciutils
    lshw
    unzip
    unrar
    p7zip
    inputs.fh.packages.x86_64-linux.default
    efibootmgr
  ];
}
