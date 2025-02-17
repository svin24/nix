{...}: {
  programs.nvf = {
    enable = true;
    settings = {
      vim.globals.mapleader = " ";
      vim = {
        theme.enable = false;

        telescope = {
          enable = true;
          mappings.liveGrep = "<leader>sg";
          mappings.findFiles = "<leader>sf";
        };
        autocomplete.nvim-cmp.enable = true;
        formatter.conform-nvim.enable = true;
        git.gitsigns.enable = true;

        languages = {
          enableLSP = true;
          enableFormat = true;
          enableDAP = true;
          enableExtraDiagnostics = true;
          enableTreesitter = true;

          nix.enable = true;
          ts.enable = true;
          rust.enable = true;
        };
      };
    };
  };
}
