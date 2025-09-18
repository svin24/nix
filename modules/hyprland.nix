{ pkgs, ... }:
{
  xdg.portal = {
    enable = true;
    #extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    xdgOpenUsePortal = true;
  };
  services = {
    hypridle.enable = true;
    greetd.enable = true;
  };
  services.gnome.gnome-keyring.enable = true;
  services.power-profiles-daemon.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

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
    j4-dmenu-desktop
    bemenu
    rofi
    mako
    swaybg
    yazi
    slurp
    wl-clipboard
    brightnessctl
    playerctl
    lxqt.pavucontrol-qt
    bluetuith
    vanilla-dmz
  ];
}
