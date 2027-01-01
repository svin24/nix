# Plasma-side fcitx5: KWin virtual keyboard, hide the XDG autostart copy,
# and keep Plasma from owning the keyboard layout.
{
  lib,
  pkgs,
  osConfig ? { },
  ...
}:
let
  imPackage = osConfig.i18n.inputMethod.package or null;
  fcitxDesktop =
    if imPackage != null then
      "${imPackage}/share/applications/fcitx5-wayland-launcher.desktop"
    else
      "/run/current-system/sw/share/applications/fcitx5-wayland-launcher.desktop";

  # kwriteconfig6 escapes "[$e]", so it cannot write KConfig's immutable key.
  # Edit only the InputMethod line and leave the rest of kwinrc alone.
  setKwinInputMethod = pkgs.writeShellScript "set-kwin-input-method" ''
    set -euo pipefail
    path="$1"
    file="''${XDG_CONFIG_HOME:-$HOME/.config}/kwinrc"
    mkdir -p "$(dirname "$file")"
    touch "$file"
    ${pkgs.gawk}/bin/awk -v path="$path" '
      function emit() { print "InputMethod[$e]=" path }
      BEGIN { inway = 0; done = 0; seen = 0 }
      /^\[/ {
        if (inway && !done) emit()
        inway = ($0 == "[Wayland]")
        if (inway) seen = 1
      }
      inway && /^InputMethod(\[\$e\])?=/ { emit(); done = 1; next }
      { print }
      END {
        if (!seen) {
          if (NR > 0) print ""
          print "[Wayland]"
          emit()
        } else if (inway && !done) emit()
      }
    ' "$file" > "$file.tmp"
    mv "$file.tmp" "$file"
  '';
in
{
  xdg.configFile."autostart/org.fcitx.Fcitx5.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  xdg.configFile."kxkbrc".text = ''
    [Layout]
    DisplayNames=
    LayoutList=us
    Options=
    ResetOldOptions=true
    Use=false
    VariantList=
  '';

  home.activation.kwin-input-method = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${setKwinInputMethod} ${lib.escapeShellArg fcitxDesktop}
  '';
}
