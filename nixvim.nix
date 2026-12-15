{ pkgs, ... }:

{
  programs.nixvim = {
    enable = true;
    nixpkgs.useGlobalPackages = true;

    viAlias = true;
    vimAlias = true;

    globals.mapleader = " ";

    # =========================
    # Editor básico
    # =========================
    opts = {
      number = true;
      relativenumber = true;

      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;

      smartindent = true;
      termguicolors = true;

      cursorline = true;
      scrolloff = 8;
      signcolumn = "yes";

      ignorecase = true;
      smartcase = true;
    };

    # =========================
    # Tema
    # =========================
    colorschemes.tokyonight = {
      enable = true;
      settings.style = "night";
    };

    # =========================
    # UI
    # =========================
    plugins = {
      web-devicons.enable = true;
      which-key.enable = true;
      lualine.enable = true;

      # =========================
      # Explorer (sidebar)
      # =========================
      oil.enable = true;

      # =========================
      # Git
      # =========================
      gitsigns.enable = true;

      # =========================
      # Treesitter
      # =========================
      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
      };

      # =========================
      # Telescope (Ctrl+P)
      # =========================
      telescope = {
        enable = true;

        extensions = {
          fzf-native.enable = true;
        };
      };

      # =========================
      # Autocomplete (CMP)
      # =========================
      cmp = {
        enable = true;

        settings = {
          autoEnableSources = true;

          sources = [
            { name = "nvim_lsp"; }
            { name = "buffer"; }
            { name = "path"; }
          ];
        };
      };

      # =========================
      # LSP (IDE engine)
      # =========================
      lsp = {
        enable = true;

        servers = {
          clangd.enable = true;
          pyright.enable = true;
          lua_ls.enable = true;
          bashls.enable = true;
          nixd.enable = true;
        };
      };

      # =========================
      # Formatting
      # =========================
      none-ls = {
        enable = true;

        sources.formatting = {
          stylua.enable = true;
          nixfmt.enable = true;
          clang_format.enable = true;
          black.enable = true;
          shfmt.enable = true;
        };
      };

      # =========================
      # Snippets
      # =========================
      luasnip.enable = true;
      cmp_luasnip.enable = true;

      # =========================
      # Debugger (DAP)
      # =========================
      dap.enable = true;
      dap-ui.enable = true;
      dap-python.enable = true;
      dap-lldb = {
        enable = true;
        settings.codelldb_path = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";
      };

      # =========================
      # UndoTree - Visualizar histórico de edições
      # =========================
      undotree = {
        enable = true;
        settings = {
          WindowLayout = 2;           # Layout avançado (árvore + diff)
          SplitWidth = 40;            # Largura da janela
          DiffAutoOpen = true;        # Abrir diff automaticamente
          HighlightChangedText = true;
          SetFocusWhenOpen = true;    # Focar undotree ao abrir
        };
      };

      # =========================
      # Plugins extras
      # =========================
      nvim-autopairs.enable = true;
      comment.enable = true;
      bufferline.enable = true;
      toggleterm.enable = true;
      trouble.enable = true;
      tmux-navigator.enable = true;
    };

    # =========================
    # ATALHOS (VSCode STYLE)
    # =========================
    keymaps = [
      # 🔍 Search (Ctrl+P style)
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>Telescope find_files<CR>";
      }

      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<CR>";
      }

      # 📁 Explorer
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Oil<CR>";
      }

      # 📑 Buffers (abas)
      {
        mode = "n";
        key = "<leader>bb";
        action = "<cmd>Telescope buffers<CR>";
      }

      {
        mode = "n";
        key = "<leader>bn";
        action = "<cmd>bnext<CR>";
      }

      {
        mode = "n";
        key = "<leader>bp";
        action = "<cmd>bprevious<CR>";
      }

      # 🐛 Debugger
      {
        mode = "n";
        key = "<F5>";
        action = "<cmd>lua require'dap'.continue()<CR>";
      }

      {
        mode = "n";
        key = "<F10>";
        action = "<cmd>lua require'dap'.step_over()<CR>";
      }

      {
        mode = "n";
        key = "<F11>";
        action = "<cmd>lua require'dap'.step_into()<CR>";
      }

      {
        mode = "n";
        key = "<F12>";
        action = "<cmd>lua require'dap'.step_out()<CR>";
      }

      # ↩️ UndoTree (histórico visual)
      {
        mode = "n";
        key = "<leader>u";
        action = "<cmd>UndotreeToggle<CR>";
        options = {
          desc = "Toggle undotree (visual undo history)";
        };
      }

      # Atalho para Terminal
      {
        mode = "n";
        key = "<leader>t";
        action = "<cmd>ToggleTerm<CR>";
      }

      # Formatação via LSP / none-ls
      {
        mode = "n";
        key = "<leader>cf";
        action = "<cmd>lua vim.lsp.buf.format({ async = true })<CR>";
        options = {
          desc = "Format buffer";
        };
      }
    ];

    # =========================
    # Configurações Lua extras
    # =========================
    extraConfigLua = ''
      -- Configuração do undo persistente (fora do opts para evitar erro)
      local undodir = os.getenv("HOME") .. "/.local/share/nvim/undodir"
      if vim.fn.isdirectory(undodir) == 0 then
        vim.fn.mkdir(undodir, "p")
      end
      vim.opt.undofile = true
      vim.opt.undodir = undodir
    '';

    # =========================
    # Ferramentas externas
    # =========================
    extraPackages = with pkgs; [
      ripgrep
      fd

      clang-tools
      cmake
      gdb
      gcc

      lua-language-server
      pyright
      bash-language-server

      stylua
      nixd
    ];
  };
}
