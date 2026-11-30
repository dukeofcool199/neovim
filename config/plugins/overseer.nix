{...}: {
  plugins.overseer = {
    enable = true;

    settings.task_list.keymaps = {
      # <C-j> is LF, so Shift+Enter would fire it; see CLAUDE.md keybinding constraints.
      "<C-j>" = false;
      "<C-k>" = false;
      "<C-d>" = "keymap.scroll_output_down";
      "<C-u>" = "keymap.scroll_output_up";
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>xr";
      action = "<cmd>OverseerRun<cr>";
      options.desc = "Run task";
    }
    {
      mode = "n";
      key = "<leader>xs";
      action = "<cmd>OverseerShell<cr>";
      options.desc = "Run shell command as task";
    }
    {
      mode = "n";
      key = "<leader>xt";
      action = "<cmd>OverseerToggle!<cr>";
      options.desc = "Toggle task list";
    }
    {
      mode = "n";
      key = "<leader>xa";
      action = "<cmd>OverseerTaskAction<cr>";
      options.desc = "Task action";
    }
  ];
}
