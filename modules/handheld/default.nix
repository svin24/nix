# Minimal ROG Ally host: Steam Gaming Mode first, Plasma as the desktop,
# Handheld Daemon for the controller and TDP. Jovian owns SDDM when
# autoStart is on, so this module does not enable Plasma Login Manager.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  user = "john";
  steamImModules = pkgs.callPackage ../../pkgs/steam-im-modules.nix { };
  # Steam draws variable CJK fonts as empty boxes, and it looks for the
  # static files at the SteamOS and Debian font paths.
  steamFonts = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans-static
    noto-fonts-cjk-serif-static
    noto-fonts-color-emoji
    dejavu_fonts
    liberation_ttf
    freefont_ttf
    unifont
    gyre-fonts
    hack-font
  ];
  steamFontPaths = pkgs.runCommand "rogbee-steam-font-paths" { } ''
    mkdir -p \
      $out/share/fonts/noto-cjk \
      $out/share/fonts/opentype/noto \
      $out/share/fonts/truetype/ttf-dejavu
    ln -s ${pkgs.noto-fonts-cjk-sans-static}/share/fonts/opentype/noto-cjk/NotoSansCJK-Regular.ttc \
      $out/share/fonts/noto-cjk/NotoSansCJK-Regular.ttc
    ln -s ${pkgs.noto-fonts-cjk-sans-static}/share/fonts/opentype/noto-cjk/NotoSansCJK-Regular.ttc \
      $out/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc
    ln -s ${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf \
      $out/share/fonts/truetype/ttf-dejavu/DejaVuSans.ttf
  '';
  # SteamOS 3.9.7 Return.desktop. This Plasma ships qdbus, not qdbus6.
  steamosctl = "${pkgs.jovianPackages.steamos-manager}/bin/steamosctl";
  qdbus = "${pkgs.kdePackages.qttools}/bin/qdbus";
  gamingReturnIcon = pkgs.runCommand "rogbee-gaming-return-icon" { } ''
    mkdir -p $out/share/icons/hicolor/scalable/actions
    cp ${./gaming-return.svg} $out/share/icons/hicolor/scalable/actions/gaming-return.svg
  '';
  # desktop-file-validate rejects the SteamOS shell quoting in Exec, so the
  # same switch logic lives in a script the launcher calls.
  returnToGamingModeScript = pkgs.writeShellScript "return-to-gaming-mode" ''
    if [[ "$(${steamosctl} get-default-login-mode)" == desktop ]]; then
      exec ${steamosctl} switch-to-game-mode
    else
      exec ${qdbus} org.kde.Shutdown /Shutdown org.kde.Shutdown.logout
    fi
  '';
  returnToGamingMode = pkgs.makeDesktopItem {
    name = "Return";
    desktopName = "Return to Gaming Mode";
    exec = "${returnToGamingModeScript}";
    icon = "gaming-return";
    terminal = false;
    startupNotify = false;
  };
in
{
  nixpkgs.overlays = [
    inputs.jovian.overlays.default
    inputs.nix-cachyos-kernel.overlays.pinned
    # nixos-unstable still names this package handheld-daemon, but the wheel
    # metadata name is hhd. pythonMetadataCheckPhase fails until nixpkgs
    # renames it. https://github.com/NixOS/nixpkgs/pull/607314
    (final: prev: {
      handheld-daemon = prev.handheld-daemon.overrideAttrs {
        pname = "hhd";
      };
    })
  ];

  imports = [
    inputs.jovian.nixosModules.default
    inputs.nixos-hardware.nixosModules.asus-ally-rc71l
  ];

  boot.kernelPackages = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-deckify;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 3;

  networking.hostName = "rogbee";
  networking.networkmanager.enable = true;
  services.openssh.enable = true;

  time.timeZone = "Europe/Athens";
  i18n.defaultLocale = "en_US.UTF-8";

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.graphics.enable = true;
  hardware.steam-hardware.enable = true;

  users.users.${user} = {
    isNormalUser = true;
    description = "john";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "input"
    ];
    initialPassword = "rogbee";
  };

  security.sudo.wheelNeedsPassword = false;

  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = lib.mkForce false;

  # Handheld with no password prompt. [$i] keeps the user config from
  # turning the lock screen back on.
  environment.etc."xdg/kscreenlockerrc".text = ''
    [Daemon][$i]
    Autolock=false
    Lock=false
    LockOnResume=false
    LockOnStart=false
    RequirePassword=false
  '';
  environment.etc."xdg/powerdevilrc".text = ''
    [AC][Display][$i]
    LockBeforeTurnOffDisplay=false

    [Battery][Display][$i]
    LockBeforeTurnOffDisplay=false

    [LowBattery][Display][$i]
    LockBeforeTurnOffDisplay=false
  '';
  programs.kde-pim.enable = false;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    oxygen-icons
    plasma-browser-integration
  ];

  fonts.packages = steamFonts;

  jovian.steam = {
    enable = true;
    autoStart = true;
    inherit user;
    desktopSession = "plasma";
  };

  jovian.decky-loader.enable = true;

  # SteamOS keeps Return.desktop on the Plasma desktop and refreshes it at login.
  systemd.user.services.rogbee-return-to-gaming-mode = {
    description = "Install the Return to Gaming Mode desktop shortcut";
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "XDG_CURRENT_DESKTOP=KDE";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "rogbee-return-to-gaming-mode" ''
        desktop_dir="''${XDG_DESKTOP_DIR:-$HOME/Desktop}"
        mkdir -p "$desktop_dir"
        install -m 0755 ${returnToGamingMode}/share/applications/Return.desktop \
          "$desktop_dir/Return.desktop"
      '';
    };
  };

  # Steam's keyboard opens through the running client. Start Steam in Plasma too.
  systemd.user.services.rogbee-steam-desktop = {
    description = "Start Steam in Plasma desktop mode";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "XDG_CURRENT_DESKTOP=KDE";
    serviceConfig = {
      ExecStartPre = "${pkgs.writeShellScript "rogbee-steam-cef" ''
        mkdir -p "$HOME/.local/share/Steam"
        touch "$HOME/.local/share/Steam/.cef-enable-remote-debugging"
      ''}";
      ExecStart = "${config.programs.steam.package}/bin/steam";
      Restart = "on-failure";
    };
  };

  # Ask GTK and Qt 5 apps to open the Steam keyboard for text fields.
  environment.systemPackages = [
    steamImModules
    pkgs.prismlauncher
    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.helium
    inputs.hytale-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
    gamingReturnIcon
    returnToGamingMode
  ]
  ++ (with pkgs; [
    git
    wget
    pciutils
    usbutils
  ]);
  environment.sessionVariables = {
    GTK_IM_MODULE = "steam";
    QT_IM_MODULE = "steam";
  };
  environment.variables.QT_PLUGIN_PATH = [
    "${steamImModules}/${pkgs.qt5.qtbase.qtPluginPrefix}"
  ];

  # Keep the variable CJK fonts out of Steam. They stay available to the
  # rest of the system through the NixOS default font set.
  programs.steam.fontPackages = steamFonts ++ [ steamFontPaths ];

  # Jovian turns InputPlumber on for steamos-manager. HHD needs the
  # controller instead, so force InputPlumber and the other TDP daemons off.
  services.inputplumber.enable = lib.mkForce false;
  services.powerstation.enable = lib.mkForce false;
  programs.steam.extest.enable = lib.mkForce false;

  services.handheld-daemon = {
    enable = true;
    inherit user;
    ui.enable = true;
    adjustor.enable = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  services.flatpak.enable = true;
  xdg.portal.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.nh.enable = true;
  programs.nh.clean = {
    enable = true;
    dates = "Wed 03:15";
    extraArgs = "--keep-since 7d --keep 3";
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ user ];
  };

  # Calendar approximation of every 3 days. A missed run fires on the next boot.
  # /etc/nixos only points at github:svin24/nix. The oneshot below pulls that
  # flake; nixos-upgrade then rebuilds. No files on the device are edited.
  system.autoUpgrade = {
    enable = true;
    flake = "/etc/nixos#rogbee";
    dates = "*-*-1/3 04:40";
    randomizedDelaySec = "45min";
    allowReboot = false;
  };

  systemd.services.rogbee-flake-update = {
    description = "Update the rogbee flake lock before auto-upgrade";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.nix}/bin/nix flake update nix-config --flake /etc/nixos";
    };
  };

  systemd.timers.rogbee-flake-update = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-1/3 04:10";
      Persistent = true;
      RandomizedDelaySec = "20min";
    };
  };

  systemd.services.nixos-upgrade = {
    after = [ "rogbee-flake-update.service" ];
    wants = [ "rogbee-flake-update.service" ];
  };

  system.stateVersion = "25.05";
}
