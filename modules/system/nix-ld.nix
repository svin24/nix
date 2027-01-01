{ pkgs, ... }:
{
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    curl
    dbus
    expat
    fontconfig
    freetype
    fuse # libfuse.so.2, what most AppImage runtimes dlopen
    fuse3
    gdk-pixbuf
    glib
    gtk3
    icu
    libGL
    libappindicator-gtk3
    libdrm
    libglvnd
    libnotify
    libpulseaudio
    libunwind
    libusb1
    libuuid
    libxkbcommon
    libxml2
    mesa
    nspr
    nss
    openssl
    pango
    pipewire
    stdenv.cc.cc
    systemd
    # gow3 (and other Vulkan AppImages): SDL dlopens GL/Wayland/audio,
    # libgow3gpu needs libvulkan, libavutil is linked to VA-API/VPL/OpenCL.
    libdecor
    libva
    libvdpau
    libvpl
    ocl-icd
    vulkan-loader
    libX11
    libXScrnSaver
    libXcomposite
    libXcursor
    libXdamage
    libXext
    libXfixes
    libXi
    libXrandr
    libXrender
    libXtst
    libxcb
    libxkbfile
    libxshmfence
    libICE
    libSM
    zlib
  ];

  # binfmt sends *.AppImage here. The FHS already has the AppImage excludelist
  # (Vulkan, X11, Wayland, PipeWire). These are the ones that list does not
  # cover, and that the gow3 AppImage fails to start without.
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs =
        pkgs: with pkgs; [
          libdecor
          libva
          libvpl
          ocl-icd
          gamemode
          mangohud
        ];
    };
  };
}
