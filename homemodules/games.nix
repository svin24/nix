{pkgs, ...}: {
  home.packages = with pkgs; [
    retroarch-bare
    prismlauncher
    shadps4
    #xivlauncher
  ];
}
