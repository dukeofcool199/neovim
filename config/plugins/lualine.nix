{...}: let
in {
  plugins.lualine = {
    enable = true;

    settings = {
      options = {
        theme = "auto";
        icons_enabled = true;
        component_separators = "";
        section_separators = {
          left = "";
          right = "";
        };
        disabled_filetypes = {
          winbar = ["dashboard" "NvimTree"];
        };
      };

      # nixvim strips empty lists, which would leave lualine's branch/diff/diagnostics default.
      sections.lualine_b.__raw = "{}";
      sections.lualine_c = [
        {
          __unkeyed-1 = "filename";
          path = 1;
        }
      ];
      inactive_sections.lualine_c = [
        {
          __unkeyed-1 = "filename";
          path = 1;
        }
      ];

      extensions = ["quickfix" "nvim-tree" "toggleterm" "fzf"];
    };
  };
}
