{ pkgs, ... }:
{
  programs = {
    gamescope = {
      enable = true;
      capSysNice = false;
      enableWsi = true;
    };
    gamemode.enable = true;

    steam = {
      enable = true;
      # Host systemPackages are invisible inside Steam's FHS. libsecret must be
      # listed here too so XIVLauncher/XLM can reach KWallet via Secret Service.
      extraPackages = [
        pkgs.mangohud
        pkgs.libsecret
      ];
      gamescopeSession = {
        enable = true;
        args = [
          "--adaptive-sync"
          "--hdr-enabled"
          "--mangoapp"
          "--rt"
          "--expose-wayland"
          "--force-grab-cursor"
          "--hide-cursor-delay"
          "3000"
          "--fade-out-duration"
          "200"
          "--xwayland-count"
          "2"
          "--default-touch-mode"
          "4"
          "--prefer-output"
          "*,eDP-1"
        ];
        env = {
          ENABLE_GAMESCOPE_WSI = "1";
          DXVK_HDR = "1";
          SDL_VIDEO_MINIMIZE_ON_FOCUS_LOSS = "0";
          STEAM_GAMESCOPE_VRR_SUPPORTED = "1";
          STEAM_GAMESCOPE_HDR_SUPPORTED = "1";
          STEAM_GAMESCOPE_HAS_TEARING_SUPPORT = "1";
          STEAM_GAMESCOPE_TEARING_SUPPORTED = "1";
          STEAM_GAMESCOPE_NIS_SUPPORTED = "1";
          STEAM_GAMESCOPE_DYNAMIC_FPSLIMITER = "1";
          STEAM_GAMESCOPE_FANCY_SCALING_SUPPORT = "1";
          STEAM_GAMESCOPE_COLOR_MANAGED = "1";
          STEAM_MANGOAPP_PRESETS_SUPPORTED = "1";
          STEAM_USE_MANGOAPP = "1";
          STEAM_DISABLE_MANGOAPP_ATOM_WORKAROUND = "1";
          STEAM_MANGOAPP_HORIZONTAL_SUPPORTED = "1";
          STEAM_MULTIPLE_XWAYLANDS = "1";
          STEAM_DISABLE_AUDIO_DEVICE_SWITCHING = "1";
        };
        steamArgs = [
          "-gamepadui"
          "-steamos3"
          "-steampal"
          "-pipewire-dmabuf"
        ];
      };
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
    };
  };

  environment.systemPackages = [
    pkgs.mangohud
    pkgs.gamescope
  ];

  hardware.steam-hardware.enable = true;

  # setuid bwrap so Steam's FHS sandbox can create user namespaces
  security.wrappers.bwrap = {
    source = "${pkgs.bubblewrap}/bin/bwrap";
    owner = "root";
    group = "root";
    setuid = true;
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="input", ATTRS{idVendor}=="2dc8", ATTRS{idProduct}=="3106", MODE="0660", GROUP="input"
  '';
}
