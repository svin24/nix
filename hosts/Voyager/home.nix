# Standalone Home Manager on Fedora. Shell only.
# programs.bash stays off: enabling it makes Home Manager replace ~/.bashrc.
# shell.nix and zoxide.nix do that, so they stay commented. session-env.nix
# covers PATH and zoxide through ~/.bashrc.d.
{ config, root, ... }:
{
  imports = [
    # Plasma user settings.
    # (root + /home/modules/plasma)
    # (root + /home/modules/fcitx.nix)
    (root + /home/modules/base.nix)
    # PATH / toolchain dirs, and zoxide via ~/.bashrc.d.
    (root + /home/modules/session-env.nix)
    # node/npx/bun/claude-mem in ~/.local/bin for Claude Code plugin hooks.
    # (root + /home/modules/git.nix)
    # (root + /home/modules/shell.nix)
    # (root + /home/modules/direnv.nix)
    # (root + /home/modules/zoxide.nix)
    # (root + /home/modules/rmbars)
    # (root + /home/modules/grok-build.nix)
    # (root + /home/modules/opencode.nix)
    # (root + /home/modules/zed.nix)
    # (root + /home/modules/vscodium.nix)
    # (root + /home/modules/helix.nix)
    # (root + /home/modules/distrobox.nix)
    # (root + /home/modules/gpu.nix)
    # (root + /home/modules/fastfetch)
    # (root + /home/modules/autolith.nix)
    # (root + /home/modules/antigravity-hub.nix)
  ];

  # base.nix turns the hook on with mkDefault so it lands in a managed
  # ~/.bashrc. On Fedora that file stays the distro one, so hook bashrc.d.
  programs.devenv.enableBashIntegration = false;

  home.file.".bashrc.d/devenv.sh".text = ''
    eval "$(${config.programs.devenv.package}/bin/devenv hook bash)"
  '';

  # direnv + nix-direnv without programs.bash (which would replace ~/.bashrc);
  # hooked from ~/.bashrc.d like devenv.
  programs.direnv = {
    enable = true;
    enableBashIntegration = false;
    nix-direnv.enable = true;
    silent = true;
  };

  home.file.".bashrc.d/direnv.sh".text = ''
    eval "$(${config.programs.direnv.package}/bin/direnv hook bash)"
  '';
}
