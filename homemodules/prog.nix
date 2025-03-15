{pkgs, ...}: {
  home.packages = with pkgs; [
    # programming
    clang-tools
    lldb

    zig
    zls

    cargo
    rust-analyzer

    deno

    # terminal
    ffmpeg-full
    yt-dlp

    # graphical
    qbittorrent
    krita
    # brave
    scanmem
    #thunderbird
    nextcloud-client
    unityhub
    discord
    mullvad-browser
    kdePackages.kdenlive
    libreoffice

    #qview
    mpv
    zathura
  ];
}
