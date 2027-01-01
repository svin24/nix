{ ... }:
{
  # non-NixOS GPU accel
  targets.genericLinux.enable = true;
  targets.genericLinux.gpu.enable = true;
}
