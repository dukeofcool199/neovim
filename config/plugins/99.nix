# 99 -- selection rewrite and project search, driven by the claude CLI.
{pkgs, ...}: let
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

      --- Load project-local 99 config from `.99.lua` in the cwd.
      --- The file should return a table of options to merge over base_config.
      local function load_project_config()
        local path = vim.uv.cwd() .. "/.99.lua"
        if vim.fn.filereadable(path) == 0 then
          return {}
        end
        local ok, cfg = pcall(dofile, path)
        if not ok then
          vim.notify("99: failed to load " .. path .. ": " .. tostring(cfg), vim.log.levels.WARN)
          return {}
        end
        if type(cfg) ~= "table" then
          return {}
        end
        return cfg
      end

      local function apply99()
        local project = load_project_config()
        -- Preserve a model chosen through the 99 picker across reloads,
        -- unless the project config explicitly sets one.
        local ok, current_model = pcall(_99.get_model)
        local runtime = {}
        if ok and current_model ~= nil and current_model ~= "" then
          runtime.model = current_model
        end
        _99.setup(vim.tbl_deep_extend("force", base_config, runtime, project))
      end

      apply99()
      vim.api.nvim_create_autocmd("DirChanged", {
        pattern = "*",
        callback = apply99,
      })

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
        apply99()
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
