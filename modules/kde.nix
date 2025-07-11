{ pkgs, ... }:
{
  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  environment.systemPackages = with pkgs.kdePackages; [ plasma-vault ];
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    plasma-browser-integration
    elisa
    #gwenview
  ];
  programs.ssh = {
    startAgent = true;
    enableAskPassword = true;
  };
}
