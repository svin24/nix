{ pkgs, ... }:
{
  programs.helix = {
    enable = true;
    themes = {
      settings = {
        #theme = "dark_plus";
        editor = {
          line-number = "relative";
          lsp.display-messages = true;
          cursor-shape = {
            insert = "bar";
            normal = "block";
            select = "underline";
          };
        };

      };
      package = pkgs.evil-helix;

      # LANGUAGE CONFIGURATION
      languages = {
        language-server = {
          nixd = {
            command = "${pkgs.nixd}/bin/nixd";
            config.nixd = {
              formatting.command = [ "${pkgs.nixfmt-rfc-style}/bin/nixfmt" ];
            };
          };
          nil = {
            command = "${pkgs.nil}/bin/nil";
          };
          #        marksman = {
          #          command = getExe pkgs.marksman;
          #          args = [ "server" ];
          #        };
          #        mpls = {
          #          command = getExe pkgs.mpls;
          #          args = [
          #            "--dark-mode"
          #            "--enable-footnotes"
          #            "--enable-wikilinks"
          #            "--enable-emoji"
          #          ];
          #        };
        };
        language = [
          {
            name = "nix";
            language-servers = [
              "nixd"
              "nil"
            ];
            auto-format = true;
          }
          #        {
          #          name = "markdown";
          #          language-servers = [
          #            "marksman"
          #            "mpls"
          #          ];
          #        }
        ];
      };
    };
  };
}
