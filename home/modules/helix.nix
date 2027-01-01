{ ... }:

{
  programs.helix = {
    enable = true;
    defaultEditor = false;

    settings = {
      theme = "dark_plus";

      editor = {
        line-number = "absolute";
        search.smart-case = true;
        true-color = true;
        idle-timeout = 250;
        mouse = true;
        auto-format = true;
        completion-trigger-len = 1;
        cursorline = true;
        color-modes = true;
        indent-guides.render = true;
        soft-wrap.enable = true;

        lsp = {
          display-messages = true;
          auto-signature-help = true;
          snippets = true;
        };

        gutters.layout = [
          "diagnostics"
          "spacer"
          "line-numbers"
          "spacer"
          "diff"
        ];
      };
    };

    # Commands are PATH lookups. Language servers come from devenv (or nil/nixfmt on PATH).
    languages = {
      language-server = {
        lua-language-server = {
          command = "lua-language-server";
        };

        clangd = {
          command = "clangd";
          args = [
            "--background-index"
            "--clang-tidy"
            "--completion-style=bundled"
            "--cross-file-rename"
            "--header-insertion=iwyu"
          ];
        };

        nil = {
          command = "nil";
          config.nil = {
            formatting.command = [ "nixfmt" ];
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

      language = [
        {
          name = "lua";
          language-servers = [ "lua-language-server" ];
        }
        {
          name = "c";
          language-servers = [ "clangd" ];
        }
        {
          name = "nix";
          language-servers = [ "nil" ];
          formatter = {
            command = "nixfmt";
          };
          auto-format = true;
        }
      ];
    };
  };
}
