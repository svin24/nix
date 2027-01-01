{ ... }:
{
  imports = [
    ./base.nix
    ../ncro.nix
    ./users.nix
    ./desktop.nix
    # Mozc 2.30.5544.102 fails Qt 6.12 uic on dictionary_tool.ui. Off until that builds.
    # ./fcitx.nix
    #./virt.nix
    ./nix-ld.nix
  ];
}
