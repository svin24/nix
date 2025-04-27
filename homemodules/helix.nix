{
  pkgs,
  lib,
  ...
}: let
  inherit (lib.meta) getExe;
in {
  programs.helix = {
    enable = true;
    settings = {
      theme = "gruber-darker";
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
          command = getExe pkgs.nixd;
          config.nixd = {
            formatting.command = [ "${getExe pkgs.alejandra}" ];
          };
        };
        nil = {
          command = getExe pkgs.nil;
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
}
