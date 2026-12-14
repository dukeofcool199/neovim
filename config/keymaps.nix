{...}: {
  keymaps = [
    # Exit terminal mode
    {
      mode = "t";
      key = "<C-o>";
      action = "<C-\\><C-n>";
      options = {
        silent = true;
        noremap = true;
      };
    }

    # Window navigation
    {
      mode = "n";
      key = "<C-k>";
      action = ":wincmd k<cr>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<C-j>";
      action = ":wincmd j<cr>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<C-h>";
      action = ":wincmd h<cr>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<C-l>";
      # Overrides CTRL-L-default, which is what clears 0.13 multicursors; keep that job when any exist.
      action.__raw = ''
        function()
          local ns = vim.api.nvim_create_namespace("nvim.multicursor")
          if #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { limit = 1 }) > 0 then
            vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
            vim.cmd.nohlsearch()
          else
            vim.cmd.wincmd("l")
          end
        end
      '';
      options = {
        silent = true;
        noremap = true;
        desc = "Clear multicursors, else window right";
      };
    }

    # zq is a same-finger pinky roll; M gives up "middle of window".
    {
      mode = ["n" "x"];
      key = "M";
      action = "zq";
      options = {
        noremap = true;
        desc = "Multicursor at {motion} targets (zq)";
      };
    }

    # Remap increment/decrement since C-a/C-x are used by OpenCode
    {
      mode = "n";
      key = "+";
      action = "<C-a>";
      options = {
        silent = true;
        noremap = true;
        desc = "Increment";
      };
    }
    {
      mode = "n";
      key = "_";
      action = "<C-x>";
      options = {
        silent = true;
        noremap = true;
        desc = "Decrement";
      };
    }

    # LSP hover (global fallback; Haskell overrides this buffer-locally via haskell-tools.nix)
    {
      mode = "n";
      key = "gh";
      action.__raw = "vim.lsp.buf.hover";
      options = {
        silent = true;
        desc = "Hover (LSP)";
      };
    }

    # LSP restart
    {
      mode = "n";
      key = "<leader>r";
      action = "<cmd>lsp restart<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Restart LSP";
      };
    }

    # Buffer management
    {
      mode = "n";
      key = "<leader>bd";
      action = "<cmd>BD<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Delete Buffer";
      };
    }
    {
      mode = "n";
      key = "<C-.>";
      action = "<cmd>bnext<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Next Buffer";
      };
    }
    {
      mode = "n";
      key = "<C-,>";
      action = "<cmd>bprevious<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Previous Buffer";
      };
    }

    # Split management
    {
      mode = "n";
      key = "<leader>sv";
      action = "<cmd>vsplit<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Vertical Split";
      };
    }
    {
      mode = "n";
      key = "<leader>sh";
      action = "<cmd>split<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Horizontal Split";
      };
    }
    {
      mode = "n";
      key = "<leader>te";
      action = "<cmd>TermNew<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Term exec prompt";
      };
    }
    {
      mode = "n";
      key = "<leader>jj";
      action = "<cmd>TermExec cmd=jjui<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "jjui";
      };
    }
    {
      mode = "n";
      key = "<leader>qq";
      action = "<cmd>q!<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Save";
      };
    }
    {
      mode = "n";
      key = "<leader>m";
      action = "<cmd>!make<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "make";
      };
    }
    {
      mode = "n";
      key = "<leader>M";
      action = "<cmd>terminal make<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "terminal make";
      };
    }

    {
      mode = "n";
      key = "<leader>ss";
      action = "<cmd>w!<cr>";
      options = {
        silent = true;
        noremap = true;
        desc = "Save";
      };
    }
  ];
}
