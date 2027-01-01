{ root, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    # Fedora install. NixOS modules stay off until turned back on.
    # (root + /modules/system)
    # (root + /modules/kde)
    # (root + /modules/pkgs)
    # (root + /modules/games)
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";
  home-manager.extraSpecialArgs = {
    inherit root inputs;
  };

  home-manager.users.john = {
    imports = [ ./home.nix ];
  };

  networking.hostName = "Orion";

  boot.loader.limine.secureBoot.enable = true;

  system.stateVersion = "25.05";
}
