# Runtime for Claude Code plugins (claude-mem, context-mode).
# Their hooks prepend ~/.local/bin to PATH and call `node`, `npx`, `bun` and
# `claude-mem` directly, so link everything there instead of relying on the
# shell PATH that Claude Code may or may not inherit.
#
# claude-mem is not in nixpkgs; it is installed with npm into
# NPM_CONFIG_PREFIX (~/.local/share/npm, see session-env.nix):
#   npm install -g claude-mem
# The ~/.local/bin/claude-mem link points there (dangling until installed).
{ config, pkgs, ... }:
let
  nodejs = pkgs.nodejs_24;
  link = path: config.lib.file.mkOutOfStoreSymlink path;
in
{
  home.packages = [
    nodejs
    pkgs.bun
  ];

  home.file = {
    ".local/bin/node".source = "${nodejs}/bin/node";
    ".local/bin/npm".source = "${nodejs}/bin/npm";
    ".local/bin/npx".source = "${nodejs}/bin/npx";
    ".local/bin/bun".source = "${pkgs.bun}/bin/bun";
    ".local/bin/bunx".source = "${pkgs.bun}/bin/bunx";
    ".local/bin/claude-mem".source =
      link "${config.home.homeDirectory}/.local/share/npm/bin/claude-mem";
  };
}
