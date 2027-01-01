{ ... }:
{
  programs.opencode = {
    enable = true;

    settings = {
      autoupdate = false;

      lsp = {
        intelephense = {
          command = [
            "intelephense"
            "--stdio"
          ];
          extensions = [ ".php" ];
        };
        nil = {
          command = [
            "nil"
            "--stdio"
          ];
          extensions = [ ".nix" ];
        };
      };
      formatter = {
        nix = {
          command = [ "nixfmt" ];
          extensions = [ ".nix" ];
        };
      };
    };
  };

  # home.sessionVariables = {
  #   OPENAI_BASE_URL = "http://127.0.0.1:8080/v1";
  #   OPENAI_API_KEY = "sk-llama";
  # };
  # xdg.configFile."opencode/web.env".text = ''
  #   OPENCODE_DISABLE_EMBEDDED_WEB_UI=1
  # '';
}
