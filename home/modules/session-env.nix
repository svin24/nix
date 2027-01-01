# Fedora / non-NixOS safe shell env.
# Does NOT enable programs.bash — Home Manager never touches ~/.bashrc,
# ~/.profile, or ~/.bash_profile.
#
# Env/PATH live in hm-session-vars.sh (via home.session*).
# Fedora's ~/.bashrc already sources ~/.bashrc.d, so the session file and
# interactive hooks (zoxide) go there.
{ config, pkgs, ... }:
{
  # Toolchain roots under ~/.local/share (avoid collisions across npm/bun/deno/…).
  home.sessionVariables = {
    NIXPKGS_ALLOW_UNFREE = "1";

    NPM_CONFIG_PREFIX = "$HOME/.local/share/npm";
    BUN_INSTALL = "$HOME/.local/share/bun";
    DENO_INSTALL = "$HOME/.local/share/deno";

    CARGO_HOME = "$HOME/.local/share/cargo";
    RUSTUP_HOME = "$HOME/.local/share/rustup";
    GOPATH = "$HOME/.local/share/go";
    ANDROID_HOME = "$HOME/.local/share/android";
  };

  # Highest priority first. HM prepends this block to PATH in hm-session-vars.sh.
  # Mason is intentionally omitted — LSPs come from nixvim / Nix packages.
  home.sessionPath = [
    "$HOME/.grok/bin"
    "$HOME/.opencode/bin"
    "$HOME/.dotnet"
    "$HOME/.dotnet/tools"
    "$HOME/.local/odin"
    "/var/lib/flatpak/exports/bin"
    "$HOME/.local/share/flatpak/exports/bin"
    "$HOME/.local/bin"
    "$HOME/.local/share/android/platform-tools"
    "$HOME/.local/share/android/cmdline-tools/latest/bin"
    "$HOME/.local/share/go/bin"
    "$HOME/.local/share/cargo/bin"
    "$HOME/.local/share/deno/bin"
    "$HOME/.local/share/bun/bin"
    "$HOME/.local/share/npm/bin"
  ];

  # Same behavior as home/modules/zoxide.nix, without programs.bash.enable.
  programs.zoxide = {
    enable = true;
    enableBashIntegration = false;
  };

  # 00- sorts before the other snippets. The script returns early if sourced twice.
  home.file.".bashrc.d/00-hm-session-vars.sh".text = ''
    . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
  '';

  home.file.".bashrc.d/zoxide.sh".text = ''
    eval "$(${pkgs.zoxide}/bin/zoxide init bash)"

    # Omarchy-style `cd`: real paths use builtin cd, anything else is a zoxide
    # jump. Fuzzy matches print the destination so you can see where you landed.
    alias cd="zd"
    zd() {
      if (( $# == 0 )); then
        builtin cd ~ || return
      elif [[ -d $1 ]]; then
        builtin cd "$1" || return
      else
        if ! z "$@"; then
          echo "Error: Directory not found"
          return 1
        fi

        printf "\U000F17A9 "
        pwd
      fi
    }
  '';
}
