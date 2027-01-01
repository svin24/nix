{ pkgs, config, ... }:
{
  services.podman.enable = true;

  programs.distrobox = {
    enable = true;
    package = pkgs.distrobox;
    containers.fedora = {
      image = "registry.fedoraproject.org/fedora-toolbox:latest";
      home = "${config.home.homeDirectory}/.fedora";
    };
  };
}
