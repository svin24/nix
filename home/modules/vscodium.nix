{ pkgs, lib, ... }:
let
  claude = lib.getExe pkgs.claude-code;
  # Extension prepends resources/native-binary/claude when this wrapper is set.
  claudeWrapper = pkgs.writeShellScript "claude-vscode-wrapper" ''
    if [ "$#" -gt 0 ]; then
      case "$1" in
        */resources/native-binary/claude | */resources/native-binaries/*/claude)
          shift
          ;;
      esac
    fi
    exec ${claude} "$@"
  '';
in
{
  programs.vscodium = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default = {
      # Writable settings.json; Nix keys overlay on switch, UI keys persist.
      mutableUserSettings = true;
      userSettings = {
        "claudeCode.claudeProcessWrapper" = "${claudeWrapper}";
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";
        "nix.formatterPath" = "nixfmt";
        "nix.serverSettings" = {
          nil = {
            formatting = {
              command = [ "nixfmt" ];
            };
            nix = {
              binary = "nix";
              maxMemoryMB = 2560;
              flake = {
                autoArchive = true;
                autoEvalInputs = false;
                nixpkgsInputName = "nixpkgs";
              };
            };
          };
        };
      };
    };
  };
}
