{ root, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    (root + /modules/system)
    (root + /modules/kde)
    (root + /modules/pkgs)
    #(root + /modules/games)
  ];

  # HP ENVY amd_sfh / hp-wmi quirks live on branch voyager-amd-sfh until upstreamed.
  # hardware.sensor.iio.enable = true; # autorotate (needs working accel)
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";
  home-manager.extraSpecialArgs = {
    inherit root inputs;
  };

  home-manager.users.john = {
    imports = [ ./home.nix ];
  };

  networking.hostName = "Voyager";

  boot.loader.limine.secureBoot.enable = false;

  system.stateVersion = "25.05";
}
