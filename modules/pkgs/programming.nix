{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # programming
    vscodium
    evil-helix
    clang
    gcc
    clang-tools
    lldb
    meson
    zig
    zls
    cargo
    rust-analyzer
    rustc
    deno
    nil
    nixpkgs-fmt

    unityhub
  ];
}
