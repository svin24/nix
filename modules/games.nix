{
  config,
  pkgs,
  ...
}: {
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    prismlauncher
    bottles
    pcsx2
    steam-devices-udev-rules
    #cemu
    #ryujinx #installs a bunch of crap so don't bother use nix-ld
  ];
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  hardware.xone.enable = true;
}
