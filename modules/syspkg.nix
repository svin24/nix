{
  config,
  pkgs,
  inputs,
  ...
}:
let
  blenderVersions = [
    # {
    #   version = "3_6";
    #   pkg = inputs.blender-bin.packages.x86_64-linux.blender_3_6;
    # }
    #{
    #  version = "4_3";
    #  pkg = inputs.blender-bin.packages.x86_64-linux.blender_4_3;
    #}
  ];

  # Function to create a CLI binary and .desktop file for each version
  mkBlenderPackage =
    {
      version,
      pkg,
    }:
    let
      # Name for the CLI binary (e.g., blender_3_6)
      cliName = "blender_${version}";
      # Pretty name for the .desktop file (e.g., Blender 3.6)
      prettyName = "Blender ${builtins.replaceStrings [ "_" ] [ "." ] version}";
    in
    pkgs.stdenv.mkDerivation {
      name = cliName;
      # Create the CLI binary
      buildCommand = ''
        mkdir -p $out/bin
        ln -s ${pkg}/bin/blender $out/bin/${cliName}
        # Create the .desktop file
        mkdir -p $out/share/applications
        cat > $out/share/applications/${cliName}.desktop <<EOF
        [Desktop Entry]
        Name=${prettyName}
        Exec=${cliName} %f
        Type=Application
        Terminal=false
        Icon=blender
        Categories=Graphics;3DGraphics;
        Comment=3D modeling, animation, rendering and post-production
        EOF
      '';
    };

  # Generate all Blender packages
  blenderPackages = map mkBlenderPackage blenderVersions;
in
{
  # global packages
  environment.systemPackages =
    with pkgs;
    [
      # terminal
      ffmpeg-full
      yt-dlp
      cachix
      wget
      psmisc
      usbutils
      htop
      direnv
      uutils-coreutils-noprefix
      tmux
      fd
      ripgrep
      wl-clipboard
      tree
      pciutils
      lshw
      unzip
      unrar
      p7zip
      inputs.fh.packages.x86_64-linux.default
      nsxiv
      efibootmgr

      # programming
      vscodium
      evil-helix
      clang
      gcc
      clang-tools
      lldb
      meson
      zig
      zls
      cargo
      rust-analyzer
      rustc
      deno
      nil
      nixpkgs-fmt

      # graphical
      qbittorrent
      krita
      scanmem
      nextcloud-client
      mullvad-vpn
      brave
      kdePackages.kdenlive
      mpv
      alejandra
      #stremio
    ]
    ++ blenderPackages;
}
