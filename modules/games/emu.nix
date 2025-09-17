{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    retroarch-bare
    retroarch-assets

    #shadps4
  ];
}
