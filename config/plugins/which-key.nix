{...}: {
  plugins.which-key = {
    enable = true;
    settings = {
      plugins.marks = false;
      spec = [
        # Top-level leader groups
        {
          __unkeyed-1 = "<leader>9";
          group = "99";
        }
        {
          __unkeyed-1 = "<leader>a";
          group = "AI";
        }
        {
          __unkeyed-1 = "<leader>b";
          group = "Buffer";
        }
        {
          __unkeyed-1 = "<leader>B";
          group = "Bookmarks";
        }
        {
          __unkeyed-1 = "<leader>d";
          group = "Debug";
        }
        {
          __unkeyed-1 = "<leader>f";
          group = "File";
        }
        {
          __unkeyed-1 = "<leader>g";
          group = "Git";
        }
        {
          __unkeyed-1 = "<leader>h";
          group = "Haskell";
        }
        {
          __unkeyed-1 = "<leader>j";
          group = "Jujutsu";
        }
        {
          __unkeyed-1 = "<leader>m";
          group = "Multi Cursor";
        }
        {
          __unkeyed-1 = "<leader>n";
          group = "Notes";
        }
        {
          __unkeyed-1 = "<leader>na";
          group = "Alias";
        }
        {
          __unkeyed-1 = "<leader>nd";
          group = "Dailies";
        }
        {
          __unkeyed-1 = "<leader>no";
          group = "Origin";
        }
        {
          __unkeyed-1 = "<leader>o";
          group = "Org";
        }
        {
          __unkeyed-1 = "<leader>ob";
          group = "Babel";
        }
        {
          __unkeyed-1 = "<leader>q";
          group = "Quickfix";
        }
        {
          __unkeyed-1 = "<leader>S";
          group = "Scripture";
        }
        {
          __unkeyed-1 = "<leader>s";
          group = "Split";
        }
        {
          __unkeyed-1 = "<leader>t";
          group = "Toggle/Tab";
        }
        {
          __unkeyed-1 = "<leader>v";
          group = "Review";
        }
        {
          __unkeyed-1 = "<leader>w";
          group = "Workspace";
        }
        {
          __unkeyed-1 = "<leader>x";
          group = "Tasks";
        }
        {
          __unkeyed-1 = "<leader><leader>";
          group = "Hop";
        }
      ];
    };
  };
}
