{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    krita
    kdePackages.kdenlive
  ];

  fonts.packages = with pkgs; [
    fira-code
    fira-code-symbols
    cascadia-code
    inter-nerdfont
    nerd-fonts.ubuntu-sans
    nerd-fonts.ubuntu-mono
    nerd-fonts.noto
    nerd-fonts.jetbrains-mono
    ibm-plex
    terminus_font
    terminus_font_ttf
    font-awesome
  ];
}
