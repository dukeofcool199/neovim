{...}: {
  plugins.web = {
    enable = true;
    settings = {
      max_lines = 4;
      multiline_threshold = 1;
      trim_scope = "outer";
      min_window_height = 20;
    };
  };
}
