{pkgs, ...}: {
  home.packages = with pkgs; [
    clang-tools
    lldb

    zig
    zls

    cargo
    rust-analyzer
  ];
}
