# 99 -- selection rewrite and project search, driven by the claude CLI.
{pkgs, ...}: let
  # 99.nvim: selection rewrite and project search via Claude CLI providers.
  # See https://github.com/whiteboardguy/99
  plugin-99 = pkgs.vimUtils.buildVimPlugin {
    name = "99";
    src = pkgs.fetchFromGitHub {
      owner = "whiteboardguy";
      repo = "99";
      rev = "9e39fb8f2370b2f4939ec4de9756b5dc656b84cf";
      sha256 = "sha256-UcEHjs9XCsoicSKanMqPRcFRI2xPaoAML+lWGK1D67o=";
    };
    doCheck = false;
  };
in {
  extraPlugins = [plugin-99];

  extraConfigLua = ''
    do
      local _99 = require("99")

      local base_config = {
        provider = _99.Providers.PiProvider,
        -- optional: pin a model as a provider/model reference (e.g. "anthropic/claude-sonnet-4-5").
        -- if omitted, 99 uses pi's own default (settings.json defaultProvider/defaultModel).
        -- model = "anthropic/claude-sonnet-4-5",
        logger = {
          level = _99.DEBUG,
          path = "/tmp/" .. vim.fs.basename(vim.uv.cwd()) .. ".99.debug",
          print_on_error = true,
        },
        -- Outside cwd, claude's permission checks reject the temp files.
        tmp_dir = "./tmp",
        completion = {
          custom_rules = {
            vim.fn.expand("~/.claude/skills"),
            ".claude/skills",
          },
        },
        md_files = {
          "AGENT.md",
          "CLAUDE.md",
        },
      }

      -- Base config; override per-project via Neovim's built-in `.nvim.lua` (exrc).
      -- `.nvim.lua` runs after init.lua, so calling `require("99").setup({...})`
      -- there will override these defaults for that session.
      _99.setup(base_config)

      local provider_names = {
        pi = _99.Providers.PiProvider,
        claude = _99.Providers.ClaudeCodeProvider,
        opencode = _99.Providers.OpenCodeProvider,
        cursor = _99.Providers.CursorAgentProvider,
        kiro = _99.Providers.KiroProvider,
        gemini = _99.Providers.GeminiCLIProvider,
      }

      vim.api.nvim_create_user_command("NinetyNineProvider", function(opts)
        local key = opts.args
        local provider = provider_names[key]
        if not provider then
          local keys = table.concat(vim.tbl_keys(provider_names), ", ")
          vim.notify("99: unknown provider '" .. key .. "'. Use: " .. keys, vim.log.levels.ERROR)
          return
        end
        base_config.provider = provider
        base_config.model = nil
        _99.setup(base_config)
        vim.notify("99: switched to " .. key)
      end, {
        nargs = 1,
        complete = function()
          return vim.tbl_keys(provider_names)
        end,
      })

      vim.keymap.set("n", "<leader>9p", "<cmd>NinetyNineProvider pi<cr>", { desc = "99: use pi provider" })
      vim.keymap.set("n", "<leader>9c", "<cmd>NinetyNineProvider claude<cr>", { desc = "99: use claude provider" })
      vim.keymap.set("n", "<leader>9m", function()
        require("99.extensions.telescope").select_model()
      end, { desc = "99: pick model" })

      vim.api.nvim_create_user_command("NinetyNineSet", function(opts)
        local args = vim.split(opts.args, "%s+")
        local provider_key = args[1]
        local model = table.concat(args, " ", 2)
        local provider = provider_names[provider_key]
        if not provider then
          local keys = table.concat(vim.tbl_keys(provider_names), ", ")
          vim.notify("99: unknown provider '" .. provider_key .. "'. Use: " .. keys, vim.log.levels.ERROR)
          return
        end
        if model == "" then
          vim.notify("99: model required", vim.log.levels.ERROR)
          return
        end
        base_config.provider = provider
        base_config.model = model
        _99.setup(base_config)
        vim.notify("99: set to " .. provider_key .. " / " .. model)
      end, {
        nargs = "+",
        complete = function(_, cmdline)
          local parts = vim.split(vim.trim(cmdline), "%s+")
          if #parts <= 2 then
            return vim.tbl_keys(provider_names)
          end
          return {}
        end,
      })
    end
  '';

  keymaps = [
    {
      mode = "v";
      key = "<leader>9v";
      action.__raw = ''function() require("99").visual() end'';
      options = {
        desc = "99: rewrite selection";
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<leader>9s";
      action.__raw = ''function() require("99").search() end'';
      options = {
        desc = "99: search project";
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<leader>9x";
      action.__raw = ''function() require("99").stop_all_requests() end'';
      options = {
        desc = "99: stop all requests";
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<leader>9o";
      action.__raw = ''function() require("99").open() end'';
      options = {
        desc = "99: open last interaction";
        silent = true;
        noremap = true;
      };
    }
    {
      mode = "n";
      key = "<leader>9l";
      action.__raw = ''function() require("99").view_logs() end'';
      options = {
        desc = "99: view logs";
        silent = true;
        noremap = true;
      };
    }
  ];
}
