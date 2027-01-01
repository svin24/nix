{ lib, ... }:
{
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };

  # Omarchy-style `cd`: real paths use builtin cd, anything else is a zoxide
  # jump. Fuzzy matches print the destination so you can see where you landed.
  programs.bash = {
    enable = true;
    initExtra = lib.mkAfter ''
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
  };
}
