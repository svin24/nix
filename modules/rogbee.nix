# Remote rogbee system. The installed Ally imports this module and supplies
# only its own hardware-configuration.nix.
{ lib, ... }:
{
  imports = [
    ./handheld
    ./ncro.nix
  ];

  nixpkgs.config.allowUnfree = true;

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=john" ];
  };

  # Fallbacks for evaluating this repo without a real Ally disk.
  # The generated hardware-configuration.nix replaces these at install time.
  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = lib.mkDefault {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
  };
}
