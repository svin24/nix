# Plasma 6 desktop.
# Import this folder from the host to enable; comment it out to disable.
# Optional user settings live in home/modules/plasma (not imported).
# fcitx KWin/layout rc entries live in home/modules/fcitx.nix.
{ pkgs, ... }:
let
  gruber-darker-konsole = pkgs.writeTextDir "share/konsole/GruberDarker.colorscheme" (
    builtins.readFile ./files/GruberDarker.colorscheme
  );
in
{
  services.displayManager.plasma-login-manager.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Plasma 6 defaults this on; Akonadi then pulls MariaDB.
  programs.kde-pim.enable = false;

  environment.systemPackages =
    (with pkgs.kdePackages; [
      plasma-vault
      krecorder
      qrca
    ])
    ++ [ gruber-darker-konsole ];

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    # plasma-browser-integration
    oxygen-icons
  ];
}
