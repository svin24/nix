{ pkgs, ... }:
{
  home.shellAliases.zed = "zeditor";

  programs.zed-editor = {
    enable = true;
    # FHS wrapper so downloaded extension/LSP binaries can find libs like
    # libssl without system-wide nix-ld.
    package = pkgs.zed-editor.fhs;

    extensions = [ "nix" ];

    userSettings = {
      languages = {
        Nix = {
          language_servers = [
            "nil"
            "!nixd"
          ];
          formatter = "language_server";
          format_on_save = "on";
          tab_size = 2;
        };
      };

      lsp = {
        nil = {
          binary = {
            path_lookup = true;
          };
          settings = {
            nil = {
              formatting = {
                command = [ "nixfmt" ];
              };
              nix = {
                # Determinate Nix lives in the system default profile on this host.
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
  };
}
