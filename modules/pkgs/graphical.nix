{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # graphical
    qbittorrent
    krita
    scanmem
    nextcloud-client
    mullvad-vpn
    brave
    kdePackages.kdenlive
    mpv
  ];
}
