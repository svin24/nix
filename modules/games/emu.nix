{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    retroarch
    #shadps4
  ];
}
