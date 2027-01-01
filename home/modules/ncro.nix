# User-level ncro for standalone Home Manager on Fedora.
# Port 8080 is Melissa's UI on Orion, so this host listens on 8180.
# The Nix daemon still has to be pointed at http://127.0.0.1:8180.
{ config, inputs, pkgs, lib, ... }:
let
  ncro = inputs.ncro.packages.${pkgs.stdenv.hostPlatform.system}.ncro;
  configFile = pkgs.writeText "ncro.toml" ''
    [server]
    listen = "127.0.0.1:8180"
    cache_priority = 30
    want_mass_query = true

    [cache]
    db_path = "${config.home.homeDirectory}/.local/state/ncro/routes.db"

    [[upstreams]]
    url = "https://cache.nixos.org"
    priority = 10
    public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="

    [[upstreams]]
    url = "https://nix-community.cachix.org"
    priority = 20
    public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="

    [[upstreams]]
    url = "https://cache.manic.systems"
    priority = 30
    public_key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="

    [[upstreams]]
    url = "https://symbolics.cachix.org"
    priority = 40
    public_key = "symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI="

    [[upstreams]]
    url = "https://cache.lantian.pub/lantian"
    priority = 40
    public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="

    [[upstreams]]
    url = "https://nyx-cache.chaotic.cx"
    priority = 40
    public_key = "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="

    [fallback_cache]
    enabled = true
    url = "https://cache.nixos.org"
    public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="

    [logging]
    timestamps = false
  '';
in
{
  home.packages = [ ncro ];
  nix.package = pkgs.nix;

  systemd.user.services.ncro = {
    Unit = {
      Description = "Nix cache route optimizer";
      After = [ "network-online.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe ncro} --config ${configFile}";
      StateDirectory = "ncro";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "default.target" ];
  };

  nix.settings = {
    substituters = lib.mkForce [ "http://127.0.0.1:8180" ];
    extra-substituters = lib.mkForce [ ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      "symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
    ];
  };
}
