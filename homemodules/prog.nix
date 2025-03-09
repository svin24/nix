{pkgs, ...}: {
  home.packages = with pkgs; [
    # programming
    clang-tools
    lldb

    zig
    zls

    cargo
    rust-analyzer

    # terminal
    ffmpeg-full
    yt-dlp

    # graphical
    qbittorrent
    krita
    brave
    #thunderbird
    nextcloud-client
    unityhub
    discord

    qview
    mpv
    zathura
  ];
}
