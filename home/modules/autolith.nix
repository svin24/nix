# Autolith from its own flake pin. That pin keeps Autolith's nixpkgs,
# which symbolics.cachix.org is built against.
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.autolith.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # User nix.conf. extra-* is appended without trusted-user.
  nix.package = pkgs.nix;
  nix.settings = {
    extra-substituters = [ "https://symbolics.cachix.org" ];
    extra-trusted-public-keys = [
      "symbolics.cachix.org-1:Wdgpxequ4fzP4FAckIf4MqMG9OpNxWz6CttNwiGf4AI="
    ];
  };
}
