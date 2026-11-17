{pkgs, ...}: {
  plugins.dap.enable = true;

  plugins.dap-go = {
    enable = true;
    settings.delve.path = "${pkgs.delve}/bin/dlv";
    luaConfig.post = ''
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "go",
        callback = function(event)
          vim.keymap.set("n", "<leader>dt", function()
            require("dap-go").debug_test()
          end, { buffer = event.buf, desc = "Debug Go test" })
        end,
      })
    '';
  };

  plugins.dap-lldb = {
    enable = true;
    settings.codelldb_path = "${pkgs.vscode-extensions.vadimcn.vscode-lldb.adapter}/bin/codelldb";
    # dap-lldb ships only c/cpp/rust configurations
    luaConfig.post = ''
      local dap = require("dap")
      dap.configurations.zig = dap.configurations.c
      dap.configurations.odin = dap.configurations.c
    '';
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>db";
      action.__raw = "function() require('dap').toggle_breakpoint() end";
      options.desc = "Toggle breakpoint";
    }
    {
      mode = "n";
      key = "<leader>dB";
      action.__raw = "function() require('dap').set_breakpoint(vim.fn.input('Condition: ')) end";
      options.desc = "Conditional breakpoint";
    }
    {
      mode = "n";
      key = "<leader>dc";
      action.__raw = "function() require('dap').continue() end";
      options.desc = "Continue";
    }
    {
      mode = "n";
      key = "<leader>do";
      action.__raw = "function() require('dap').step_over() end";
      options.desc = "Step over";
    }
    {
      mode = "n";
      key = "<leader>di";
      action.__raw = "function() require('dap').step_into() end";
      options.desc = "Step into";
    }
    {
      mode = "n";
      key = "<leader>dO";
      action.__raw = "function() require('dap').step_out() end";
      options.desc = "Step out";
    }
    {
      mode = "n";
      key = "<leader>dl";
      action.__raw = "function() require('dap').run_last() end";
      options.desc = "Run last";
    }
    {
      mode = "n";
      key = "<leader>dq";
      action.__raw = "function() require('dap').terminate() end";
      options.desc = "Terminate";
    }
    {
      mode = "n";
      key = "<leader>dr";
      action.__raw = "function() require('dap').repl.toggle() end";
      options.desc = "Toggle REPL";
    }
    {
      mode = ["n" "v"];
      key = "<leader>dh";
      action.__raw = "function() require('dap.ui.widgets').hover() end";
      options.desc = "Hover value";
    }
    {
      mode = "n";
      key = "<leader>ds";
      action.__raw = "function() local w = require('dap.ui.widgets'); w.centered_float(w.scopes) end";
      options.desc = "Scopes";
    }
    {
      mode = "n";
      key = "<leader>df";
      action.__raw = "function() local w = require('dap.ui.widgets'); w.centered_float(w.frames) end";
      options.desc = "Frames";
    }
  ];
}
