{
  description = "NixOS configuration flake";

  # Inputs
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #nvf.url = "github:notashelf/nvf";
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    blender-bin.url = "https://flakehub.com/f/edolstra/blender-bin/*.tar.gz";
    fh.url = "https://flakehub.com/f/DeterminateSystems/fh/*.tar.gz";
  };

  # Outputs
  outputs = {
    self,
    nixpkgs,
    home-manager,
    #nvf,
    aagl,
    #blender-bin,
    #fh,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

    # Common modules shared across hosts
    commonModules = [
      #nvf.nixosModules.default
      home-manager.nixosModules.default
    ];

    # Helper function to create a NixOS system
    mkSystem = hostName: extraModules:
      nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules =
          [
            ./hosts/${hostName}/configuration.nix
          ]
          ++ commonModules
          ++ extraModules;
      };
  in {
    nixosConfigurations = {
      holox360 = mkSystem "holox360" [];

      holopc = mkSystem "holopc" [
        {
          imports = [aagl.nixosModules.default];
          nix.settings = aagl.nixConfig;
        }
      ];
    };
  };
}
