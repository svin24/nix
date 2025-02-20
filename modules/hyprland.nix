{pkgs, ...}: {
  services = {
    hypridle.enable = true;
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;
  };
  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = true;
    };
    iio-hyprland.package = true;
    hyprlock.enable = true;
  };

  environment.systemPackages = with pkgs; [
    hyprshot
    alacritty
    waybar
    mako
    swaybg
    bluetuith
    rofi-wayland
    lxqt.pavucontrol-qt
    vanilla-dmz
  ];
}
