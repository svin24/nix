{ lib, ... }:
{
  programs.devenv = {
    enable = true;
    # mkDefault so a standalone config can turn this off and hook bash from
    # ~/.bashrc.d instead. Writing initExtra only takes effect when
    # programs.bash.enable is set, and that replaces ~/.bashrc.
    enableBashIntegration = lib.mkDefault true;
  };
}
