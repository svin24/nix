# Intel Arc via the Vulkan build. Imported only from hosts/Orion.
# Weights stay on the Secondary NVMe, which fstab mounts at boot.
{ pkgs, lib, ... }:
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    environmentVariables = {
      OLLAMA_MODELS = "/run/media/john/Secondary/ollama";
      OLLAMA_VULKAN = "1";
      OLLAMA_FLASH_ATTENTION = "1";
      GGML_VK_VISIBLE_DEVICES = "0";
    };
  };

  systemd.user.services.ollama = {
    Unit = {
      After = lib.mkAfter [ "run-media-john-Secondary.mount" ];
      RequiresMountsFor = [ "/run/media/john/Secondary" ];
    };
    Service = {
      Restart = "always";
      RestartSec = 3;
    };
  };
}
