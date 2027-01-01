# Bootable graphical installer for the Ally. Build with:
#   nix build .#nixosConfigurations.rogbee-installer.config.system.build.isoImage
# After partitioning and mounting the target at /mnt, run:
#   sudo rogbee-install
{
  config,
  inputs,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  rogbeeInstall = pkgs.writeShellApplication {
    name = "rogbee-install";
    runtimeInputs = [
      config.system.build.nixos-generate-config
      config.system.build.nixos-install
      pkgs.nix
      pkgs.util-linux
      pkgs.coreutils
    ];
    text = ''
      root=''${1:-/mnt}

      if [[ $EUID -ne 0 ]]; then
        echo "rogbee-install must run as root." >&2
        exit 1
      fi

      if ! mountpoint -q "$root"; then
        echo "Mount the target root filesystem at $root first." >&2
        echo "Partition with gparted, then mount / and /boot under $root." >&2
        exit 1
      fi

      nixos-generate-config --root "$root"
      install -d "$root/etc/nixos"
      rm -f "$root/etc/nixos/configuration.nix"
      install -m 0644 ${../rogbee/installed-flake.nix} "$root/etc/nixos/flake.nix"

      # Pin the public config that this install will boot.
      nix flake lock "$root/etc/nixos"

      nixos-install --root "$root" --flake "$root/etc/nixos#rogbee" --no-root-passwd

      echo "rogbee is installed. Reboot and remove the installer media."
      echo "Later updates pull github:svin24/nix; no files on the device are edited."
    '';
  };
in
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-graphical-calamares-plasma6.nix")
  ];

  # Same handheld kernel as the installed rogbee system, so the live ISO
  # sees the Ally Wi-Fi, Bluetooth, and controller hardware.
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
  boot.kernelPackages = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-deckify;
  # ZFS is broken on this nixpkgs and the Ally install does not need it.
  boot.supportedFilesystems.zfs = lib.mkForce false;

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "rogbee-installer";
  networking.networkmanager.enable = true;
  # NetworkManager needs the D-Bus wpa_supplicant service for Wi-Fi.
  # Forcing wireless off removes that service and leaves wlp6s0 unavailable.

  # The Ally Bluetooth radio is the MT7922 USB device 0489:e0f5.
  # The stock graphical installer leaves Bluetooth off.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://cache.manic.systems"
      "https://symbolics.cachix.org"
      "https://cache.lantian.pub/lantian"
      "https://nyx-cache.chaotic.cx"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      "symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
    ];
  };

  services.openssh.enable = true;

  # Calamares writes a stock configuration.nix. Hide its autostart so the
  # install path is rogbee-install, which writes the thin flake.
  environment.etc."xdg/autostart/calamares.desktop".text = lib.mkForce ''
    [Desktop Entry]
    Hidden=true
    Type=Application
    Name=Calamares
  '';

  environment.systemPackages = [
    rogbeeInstall
    pkgs.git
    pkgs.pciutils
    pkgs.usbutils
  ];

  services.getty.helpLine = lib.mkAfter ''

    Partition the Ally disk, mount the root filesystem at /mnt and the EFI
    partition at /mnt/boot, then run:
      sudo rogbee-install
    That install keeps only /etc/nixos/flake.nix, flake.lock, and
    hardware-configuration.nix. The system itself comes from github:svin24/nix.
  '';
}
