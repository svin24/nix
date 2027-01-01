# Plasma user settings (shortcuts, Spectacle, Konsole).
# Look-and-feel / colors / icons / cursors are left to System Settings.
# fcitx lives in home/modules/fcitx.nix.
# Not imported. Keys are written in place so other Plasma rc entries stay.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  spectacleHome = "${config.home.homeDirectory}/Spectacle";
  kwriteconfig = lib.getExe' pkgs.kdePackages.kconfig "kwriteconfig6";
in
{
  # Flatpak org.kde.dolphin exports the same desktop id and wins in
  # XDG_DATA_DIRS, so the app launcher starts the sandboxed copy (no host
  # theme). PATH still finds NixOS dolphin, which is why the terminal works.
  xdg.dataFile."applications/org.kde.dolphin.desktop".source =
    "${pkgs.kdePackages.dolphin}/share/applications/org.kde.dolphin.desktop";

  home.file = {
    "Spectacle/Screenshots/.keep".text = "";
    "Spectacle/Screencasts/.keep".text = "";
  };

  programs.konsole = {
    enable = true;
    extraConfig.KonsoleWindow.RememberWindowSize = false;
  };

  home.activation.configure-plasma = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${kwriteconfig} --file kglobalshortcutsrc \
      --group services/org.kde.konsole.desktop --key _launch Meta+Return
    $DRY_RUN_CMD ${kwriteconfig} --file kglobalshortcutsrc \
      --group "KDE Keyboard Layout Switcher" --key "Switch to Next Keyboard Layout" none,,
    $DRY_RUN_CMD ${kwriteconfig} --file spectaclerc --group ImageSave \
      --key imageSaveLocation file://${spectacleHome}/Screenshots
    $DRY_RUN_CMD ${kwriteconfig} --file spectaclerc --group VideoSave \
      --key videoSaveLocation file://${spectacleHome}/Screencasts/
  '';
}
