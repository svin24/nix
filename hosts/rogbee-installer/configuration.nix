# Bootable graphical installer for the Ally. Build with:
#   nix build .#nixosConfigurations.rogbee-installer.config.system.build.isoImage
{
  lib,
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-graphical-calamares-plasma6.nix")
  ];

  # The live installer uses the stock latest kernel. The installed rogbee
  # system uses the CachyOS handheld kernel. ZFS is broken on this nixpkgs
  # and the Ally install does not need it.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.supportedFilesystems.zfs = lib.mkForce false;

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "rogbee-installer";
  networking.networkmanager.enable = true;
  networking.wireless.enable = lib.mkForce false;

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

  environment.systemPackages = with pkgs; [
    git
    pciutils
    usbutils
  ];
}
