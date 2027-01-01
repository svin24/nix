{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "rmbars";
      runtimeInputs = [
        pkgs.ffmpeg-full
        pkgs.gnugrep
        pkgs.gawk
        pkgs.coreutils
      ];
      text = builtins.readFile ./rmbars.sh;
    })
  ];
}
