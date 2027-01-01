{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    qbittorrent
    scanmem
    nextcloud-client
    mpv
    brave
    deskflow
    kdePackages.kdenlive
  ];
}
