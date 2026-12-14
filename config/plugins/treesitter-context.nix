# Pins the opening line of each enclosing function/class/block to the top of
# the window, so the current scope reads as real code rather than a breadcrumb.
{...}: {
  plugins.treesitter-context = {
    enable = true;
    settings = {
      max_lines = 4;
      multiline_threshold = 1;
      trim_scope = "outer";
      min_window_height = 20;
    };
  };
}
