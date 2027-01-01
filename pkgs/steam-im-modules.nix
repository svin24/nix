# Steam's on-screen keyboard as a GTK 3/4 and Qt 5 input method.
# Jovian does not ship this yet: https://github.com/Jovian-Experiments/Jovian-NixOS/discussions/536
{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  kdePackages,
  pkg-config,
  qt5,
  gtk3,
  gtk4,
}:

stdenv.mkDerivation {
  pname = "steam-im-modules";
  version = "20240131";

  src = fetchFromGitHub {
    owner = "valve-project";
    repo = "steam-qt-keyboard-plugin";
    rev = "jupiter-20240131";
    hash = "sha256-L9rKEUxDT0fYrvnPIMJS5/wSq1W2KowreaxeXmcCq60=";
  };

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
    pkg-config
    qt5.wrapQtAppsHook
  ];

  buildInputs = [
    qt5.qtbase
    gtk3
    gtk4
  ];

  cmakeFlags = [
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
  ];

  meta = {
    description = "Steam on-screen keyboard input method modules";
    homepage = "https://github.com/valve-project/steam-qt-keyboard-plugin";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
