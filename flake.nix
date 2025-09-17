{
  description = "NixOS configuration flake";

  # Inputs
  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2505";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Personal nvf configuration flake
    nvf.url = "github:svin24/nvf";
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    blender-bin.url = "https://flakehub.com/f/edolstra/blender-bin/*.tar.gz";
    fh.url = "https://flakehub.com/f/DeterminateSystems/fh/*.tar.gz";
  };

  # Outputs
  outputs =
    {
      self,
      determinate,
      nixpkgs,
      home-manager,
      nvf,
      aagl,
      #blender-bin,
      #fh,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Common modules shared across hosts
      commonModules = [
        determinate.nixosModules.default
        #nvf.nixosModules.default
        #home-manager.nixosModules.default
        aagl.nixosModules.default
        { environment.systemPackages = [ nvf.packages.${system}.nvf ]; }
      ];

      # Helper function to create a NixOS system
      mkSystem =
        hostName: extraModules:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules =
            [
              ./hosts/${hostName}/configuration.nix
            ]
            ++ commonModules
            ++ extraModules;
        };
    in
    {
      nixosConfigurations = {
        voyager = mkSystem "voyager" [ ];
        holopc = mkSystem "holopc" [ ];
      };
      homeConfigurations."john" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          #inherit nixgl;
        };
        modules = [
          "${self}/nixhome/home.nix"
          #{ home.packages = [ nvf.packages.${system}.nvf ]; }
        ];
      };
    };
}
