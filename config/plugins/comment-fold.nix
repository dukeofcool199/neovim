# Comment-fold mode: per-window toggle that folds every multi-line comment block
# (block comments and runs of line comments) using treesitter highlight captures,
# and restores the window's previous fold settings when toggled off.
{...}: {
  extraConfigLua = ''
    local CommentFold = {}
    _G.CommentFold = CommentFold

    local cache = {}

    local function comment_lines(buf)
      local is_comment = {}
      local parser = vim.treesitter.get_parser(buf, nil, { error = false })
      if not parser then
        return is_comment
      end
      parser:parse(true)
      parser:for_each_tree(function(tree, ltree)
        local query = vim.treesitter.query.get(ltree:lang(), "highlights")
        if not query then
          return
        end
        for id, node in query:iter_captures(tree:root(), buf) do
          if query.captures[id]:match("^comment") then
            local sr, sc, er, ec = node:range()
            -- A range ending at column 0 stops before that row (line comments
            -- that swallow their newline).
            if ec == 0 and er > sr then
              er = er - 1
            end
            local first = vim.api.nvim_buf_get_lines(buf, sr, sr + 1, false)[1] or ""
            if first:sub(1, sc):match("^%s*$") then
              is_comment[sr + 1] = true
            end
            for row = sr + 1, er do
              is_comment[row + 1] = true
            end
          end
        end
      end)
      return is_comment
    end

    local function levels(buf)
      local tick = vim.b[buf].changedtick
      local c = cache[buf]
      if c and c.tick == tick then
        return c.levels
      end
      local is_comment = comment_lines(buf)
      local result = {}
      local n = vim.api.nvim_buf_line_count(buf)
      local lnum = 1
      while lnum <= n do
        if is_comment[lnum] then
          local last = lnum
          while is_comment[last + 1] do
            last = last + 1
          end
          if last > lnum then
            result[lnum] = ">1"
            for l = lnum + 1, last - 1 do
              result[l] = "1"
            end
            result[last] = "<1"
          end
          lnum = last + 1
        else
          lnum = lnum + 1
        end
      end
      cache[buf] = { tick = tick, levels = result }
      return result
    end

    function CommentFold.expr(lnum)
      return levels(vim.api.nvim_get_current_buf())[lnum] or "0"
    end

    function CommentFold.toggle()
      local win = vim.api.nvim_get_current_win()
      local saved = vim.w[win].comment_fold_saved
      if saved then
        for name, value in pairs(saved) do
          vim.wo[win][name] = value
        end
        vim.w[win].comment_fold_saved = nil
        vim.notify("Comment folds off")
        return
      end
      local wo = vim.wo[win]
      vim.w[win].comment_fold_saved = {
        foldmethod = wo.foldmethod,
        foldexpr = wo.foldexpr,
        foldenable = wo.foldenable,
        foldlevel = wo.foldlevel,
      }
      wo.foldmethod = "expr"
      wo.foldexpr = "v:lua.CommentFold.expr(v:lnum)"
      wo.foldlevel = 0
      wo.foldenable = true
      vim.notify("Comment folds on")
    end

    vim.api.nvim_create_autocmd("BufWipeout", {
      callback = function(args)
        cache[args.buf] = nil
      end,
    })
  '';

  keymaps = [
    {
      mode = "n";
      key = "<leader>tc";
      action.__raw = "function() CommentFold.toggle() end";
      options = {
        desc = "Toggle Comment Folds";
        silent = true;
      };
    }
  ];
}
