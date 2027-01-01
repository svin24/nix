# Minimal ROG Ally host: Steam Gaming Mode first, Plasma as the desktop,
# Handheld Daemon for the controller and TDP. Jovian owns SDDM when
# autoStart is on, so this module does not enable Plasma Login Manager.
{
  lib,
  pkgs,
  inputs,
  ...
}:
let
  user = "john";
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
  programs.kde-pim.enable = false;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    oxygen-icons
    plasma-browser-integration
  ];

  jovian.steam = {
    enable = true;
    autoStart = true;
    inherit user;
    desktopSession = "plasma";
  };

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

  environment.systemPackages = with pkgs; [
    git
    wget
    pciutils
    usbutils
  ];

  system.stateVersion = "25.05";
}
