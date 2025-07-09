{ pkgs, ... }:
{
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    xdgOpenUsePortal = true;
  };
  services = {
    hypridle.enable = true;
    greetd.enable = true;
  };
  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = false;
    };
    iio-hyprland.package = true;
    hyprlock.enable = true;
    regreet.enable = true;
  };

  environment.systemPackages = with pkgs; [
    hyprshot
    ghostty
    waybar
    mako
    swaybg
    bluetuith
    rofi-wayland
    lxqt.pavucontrol-qt
    vanilla-dmz
    nsxiv
  ];
}
