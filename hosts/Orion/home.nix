# Standalone Home Manager on Fedora.
# programs.bash stays off: enabling it makes Home Manager replace ~/.bashrc.
# shell.nix, zoxide.nix, and direnv.nix do that, so they stay commented.
# session-env.nix covers PATH and zoxide through ~/.bashrc.d.
{ config, root, ... }:
{
  imports = [
    # Plasma / fcitx are NixOS desktop modules.
    # (root + /home/modules/plasma)
    # (root + /home/modules/fcitx.nix)
    (root + /home/modules/base.nix)
    (root + /home/modules/session-env.nix)
    (root + /home/modules/gpu.nix)
    # (root + /home/modules/ollama.nix)
    (root + /home/modules/llama-cpp.nix)
    #(root + /home/modules/git.nix)
    # (root + /home/modules/shell.nix)
    # (root + /home/modules/direnv.nix)
    # (root + /home/modules/zoxide.nix)
    (root + /home/modules/rmbars)
    # (root + /home/modules/opencode.nix)
    # (root + /home/modules/prismlauncher.nix)
    # (root + /home/modules/zed.nix)
    # (root + /home/modules/vscodium.nix)
    # (root + /home/modules/helix.nix)
    # (root + /home/modules/obs.nix)
    (root + /home/modules/reaper.nix)
    # (root + /home/modules/distrobox.nix)
    (root + /home/modules/socialstats.nix)
    # (root + /home/modules/autolith.nix)
    # (root + /home/modules/antigravity-hub.nix)
    (root + /home/modules/fastfetch)
  ];

  # base.nix turns the hook on with mkDefault so it lands in a managed
  # ~/.bashrc. On Fedora that file stays the distro one, so hook bashrc.d.
  programs.devenv.enableBashIntegration = false;

  home.file.".bashrc.d/devenv.sh".text = ''
    eval "$(${config.programs.devenv.package}/bin/devenv hook bash)"
  '';
}
