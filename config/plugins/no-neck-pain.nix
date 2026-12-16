{...}: {
  plugins.no-neck-pain = {
    enable = true;
    autoLoad = true;
    settings = {
      autocmds = {
        enableOnVimEnter = true;
        skipEnteringNoNeckPainBuffer = false;
      };
    };
    # The plugin sizes both pads to (columns - width) / 2 with no per-side option.
    # Cap the right pad so long lines get the room. The pad must be wider than the
    # plugin's minSideBufferWidth (10) or it is not created.
    luaConfig.post = ''
      local ui = require("no-neck-pain.ui")
      local get_side_width = ui.get_side_width
      ui.get_side_width = function(side)
        local width = get_side_width(side)
        if side == "right" and width > 12 then
          return 12
        end
        return width
      end
    '';
  };
}
