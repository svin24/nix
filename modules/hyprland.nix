{pkgs, ...}: {
  services.hypridle.enable = true;
  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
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
  ];
}
