# Local Nix cache router. Nix talks only to ncro; ncro races the upstreams.
{ inputs, lib, ... }:
{
  imports = [ inputs.ncro.nixosModules.default ];

  services.ncro = {
    enable = true;
    settings = {
      upstreams = [
        {
          url = "https://cache.nixos.org";
          priority = 10;
          public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
        }
        {
          url = "https://nix-community.cachix.org";
          priority = 20;
          public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
        }
        {
          url = "https://cache.manic.systems";
          priority = 30;
          public_key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s=";
        }
        {
          url = "https://symbolics.cachix.org";
          priority = 40;
          public_key = "symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI=";
        }
        {
          url = "https://cache.lantian.pub/lantian";
          priority = 40;
          public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
        }
        {
          url = "https://nyx-cache.chaotic.cx";
          priority = 40;
          public_key = "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk=";
        }
      ];
      fallback_cache = {
        enabled = true;
        url = "https://cache.nixos.org";
        public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
      };
      logging.timestamps = false;
    };
  };

  # ncro only helps when it is the sole substituter.
  nix.settings.substituters = lib.mkForce [ "http://127.0.0.1:8080" ];
  nix.settings.extra-substituters = lib.mkForce [ ];
}
