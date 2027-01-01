{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Placeholder until the installer writes the real disk layout.
  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = lib.mkDefault {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
  };
}
