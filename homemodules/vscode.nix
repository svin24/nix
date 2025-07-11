{ pkgs, ... }:
{
  programs.vscode.enable = true;

  home.packages = with pkgs; [
    nixd
    nixfmt-rfc-style
  ];

  home.file.".config/environment.d/30-electron-ozone-wayland.conf".text = ''
    ELECTRON_OZONE_PLATFORM_HINT=auto
  '';
}
