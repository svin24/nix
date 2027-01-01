# Copied to /etc/nixos/flake.nix by the installer.
# The machine keeps this file, flake.lock, and hardware-configuration.nix.
# System updates pull a newer github:svin24/nix and rebuild. Nothing else
# on the device is edited.
{
  inputs.nix-config.url = "github:svin24/nix";

  outputs =
    { nix-config, ... }:
    {
      nixosConfigurations.rogbee = nix-config.inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inputs = nix-config.inputs;
          root = nix-config;
        };
        modules = [
          nix-config.nixosModules.rogbee
          ./hardware-configuration.nix
        ];
      };
    };
}
