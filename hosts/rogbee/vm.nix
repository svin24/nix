# Interactive smoke test. Gamescope does not run in a VM, so this boots
# Plasma instead of Gaming Mode. The real Ally config still autostarts Steam.
{ lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/virtualisation/qemu-vm.nix")
  ];

  jovian.steam.autoStart = lib.mkForce false;
  jovian.steam.desktopSession = lib.mkForce null;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.displayManager.defaultSession = lib.mkForce "plasma";
  services.displayManager.autoLogin = {
    enable = true;
    user = "john";
  };

  virtualisation = {
    memorySize = 4096;
    cores = 4;
    graphics = true;
  };
}
