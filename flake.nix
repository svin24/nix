{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nvf.url = "github:notashelf/nvf";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    fh.url = "https://flakehub.com/f/DeterminateSystems/fh/*.tar.gz";
  };

  outputs = {
    self,
    nixpkgs,
    fh,
    nvf,
    aagl,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    nixosConfigurations = {
      # HP-x360
      hpx360 = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules = [
          ./hosts/hpx360/configuration.nix
          nvf.nixosModules.default
          inputs.home-manager.nixosModules.default
          {environment.systemPackages = [fh.packages.x86_64-linux.default];}
        ];
      };
      # PC
      holopc = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules = [
          ./hosts/holoPC/configuration.nix
          nvf.nixosModules.default
          inputs.home-manager.nixosModules.default
          {
            imports = [aagl.nixosModules.default];
            nix.settings = aagl.nixConfig; # Set up Cachix
            environment.systemPackages = [fh.packages.x86_64-linux.default];
          }
        ];
      };
    };

    # add other devices here
  };
}
