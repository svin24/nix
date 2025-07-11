{ pkgs, ... }:
{
  programs.vscode.enable = true;

  home.packages = with pkgs; [
    nixd
    nixfmt-rfc-style
  ];

  home.file.".config/code-flags.conf".text = ''
    --enable-features=UseOzonePlatform
    --ozone-platform=wayland
  '';
}
