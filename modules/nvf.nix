{pkgs, ...}: let
  accent-nvim = pkgs.vimUtils.buildVimPlugin {
    name = "accent-nvim";
    src = pkgs.fetchFromGitHub {
      owner = "svin24";
      repo = "accent.nvim";
      rev = "8bea94646cd4ccdaf0773968e0e7188887e8941a";
      sha256 = "1mm6qrhws8s9dm3p5wm84ca8kfpszn7qa28a3ckz6v8pi2sy4ycf";
    };
  };
in {
  # required for nice vim usage
  environment.systemPackages = with pkgs; [
    ripgrep
    fd
  ];
  programs.nvf = {
    enable = true;
    settings = {
      vim = {
        globals.mapleader = " ";
        clipboard.enable=true;
        clipboard.providers.wl-copy.enable= true;
        theme.enable = false;
        undoFile.enable = true;

        options = {mouse = "a";};
        telescope = {
          enable = true;
          mappings.liveGrep = "<leader>sg";
          mappings.findFiles = "<leader>sf";
        };
        autocomplete.nvim-cmp.enable = true;
        formatter.conform-nvim.enable = true;
        git.gitsigns.enable = true;

        binds.whichKey = {
          enable = true;
          setupOpts = {icons.mappings = false;};
        };
        ui.colorizer.enable = true;

        debugger = {
          nvim-dap.enable = true;
        };
        #filetree.neo-tree.enable = true;

        withNodeJs = true;
        lsp.enable = true;
        languages = {
          enableFormat = true;
          enableDAP = true;
          enableExtraDiagnostics = true;
          enableTreesitter = true;

          nix.enable = true;
          #ts.enable = true;
          rust.enable = true;
          #html.enable = true;
          #markdown.enable = true;
          #zig.enable = true;
          #clang.enable = true;
          #lua.enable = true;
          go.enable = true;
        };
        # my plugin
        extraPlugins.accent-nvim = {
          package = accent-nvim;
          setup = ''
            require('accent').setup {
                     -- color to use, removing this line uses a random accent color
                     accent_color = 'green',
                     -- custom_accent = {
                     --   fg = '#73d936', -- Hex foreground
                     --   bg = '#181818', -- Hex background
                     --   ctermfg = 196, -- Terminal foreground
                     --   ctermbg = 124, -- Terminal background
                     -- },


                     -- makes the background and some text colours darker.
                     accent_darken = false,

                     -- inverts the colour of the status line text.
                     invert_status = false,

                     -- sets the accent colour using a hash of the current directory
                     auto_cwd_color = false,

                     -- stops the background colour being set, which will use the terminal default
                     no_bg = true,
              }
              vim.cmd.colorscheme 'accent'
          '';
        };
      };
    };
  };
}
