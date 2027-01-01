{
  description = "NixOS and Home Manager configuration flake";

  nixConfig = {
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

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    socialstats = {
      url = "github:svin24/socialstats";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # symbolics.cachix.org is built against Autolith's own nixpkgs.
    autolith.url = "github:lambda-symbolics/autolith";

    # Own nixpkgs and nixvim. Not this flake's nixpkgs.
    svin-nvim.url = "github:svin24/svin.nvim";

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # Keep this flake's own nixpkgs so the handheld kernel cache hits.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    ncro.url = "github:manic-systems/ncro";

    # Current Helium Linux build. The public Helium caches only have older releases.
    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hytale-launcher = {
      url = "github:JPyke3/hytale-launcher-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    recomplauncher = {
      url = "github:elripalda/RecompLauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      mkSystem =
        hostName: extraModules:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            root = self;
          };
          modules = [
            ./hosts/${hostName}/configuration.nix
            home-manager.nixosModules.default
            {
              home-manager.sharedModules = [
                inputs.svin-nvim.homeModules.default
              ];
            }
          ]
          ++ extraModules;
        };

      mkHome =
        modules:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit inputs;
            root = self;
          };
          modules = [
            { nixpkgs.config.allowUnfree = true; }
            inputs.svin-nvim.homeModules.default
          ]
          ++ modules;
        };
    in
    {
      # Kept for the NixOS configs. Orion and Voyager currently use the
      # standalone homeConfigurations on Fedora.
      nixosConfigurations = {
        Orion = mkSystem "Orion" [ ];
        Voyager = mkSystem "Voyager" [ ];
        rogbee = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            root = self;
          };
          modules = [
            self.nixosModules.rogbee
            ./hosts/rogbee/configuration.nix
          ];
        };
        rogbee-vm = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            root = self;
          };
          modules = [
            self.nixosModules.rogbee
            ./hosts/rogbee/configuration.nix
            ./hosts/rogbee/vm.nix
          ];
        };
        rogbee-installer = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            root = self;
          };
          modules = [ ./hosts/rogbee-installer/configuration.nix ];
        };
      };

      nixosModules.rogbee = ./modules/rogbee.nix;

      homeConfigurations = {
        "john@Orion" = mkHome [ ./hosts/Orion/home.nix ];
        "john@Voyager" = mkHome [ ./hosts/Voyager/home.nix ];
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
