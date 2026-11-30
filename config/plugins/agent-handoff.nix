# Agent hand-off: delegate the mechanical tail of a change to a background claude.
#
# <leader>ah freezes the change you started as the example, gives claude its own jj
# workspace `agent-<slug>` and runs it as overseer task `agent:<slug>` while you keep
# editing. <leader>al reviews, accepts, discards or takes over a run in sidekick.
# Design: docs/superpowers/specs/2026-11-30-agent-handoff-design.md
{...}: {
  extraConfigLua = ''
    do
      local tasks = {}

      local function sh(args, cwd)
        local out = vim.system(args, { cwd = cwd, text = true }):wait()
        if out.code ~= 0 then
          error(table.concat(args, " ") .. ": " .. vim.trim(out.stderr or ""), 0)
        end
        return vim.trim(out.stdout or "")
      end

      local function guarded(fn)
        return function(...)
          local ok, err = pcall(fn, ...)
          if not ok then
            vim.notify("agent: " .. tostring(err), vim.log.levels.ERROR)
          end
        end
      end

      local function uuid4()
        math.randomseed(vim.uv.hrtime() % 2147483647)
        return (("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function(c)
          return ("%x"):format(c == "x" and math.random(0, 15) or math.random(8, 11))
        end))
      end

      local function hand_off(scope)
        vim.cmd("silent! wall")
        local root = sh({ "jj", "workspace", "root" })
        vim.ui.input({ prompt = "Agent: ", default = "finish this refactor everywhere it applies" }, guarded(function(ask)
          if not ask or ask == "" then
            return
          end

          -- An empty @ means the example is already frozen in @-; otherwise freeze @ with
          -- `jj new` so later edits never rewrite the agent's base and leave it stale.
          local at_empty = sh({ "jj", "log", "--no-graph", "-r", "@", "-T", "empty" }, root) == "true"
          local base = at_empty and "@-" or "@"
          local change = sh({ "jj", "log", "--no-graph", "-r", base, "-T", "change_id.short(8)" }, root)
          local commit = sh({ "jj", "log", "--no-graph", "-r", base, "-T", "commit_id.short(12)" }, root)
          local example = sh({ "jj", "diff", "--git", "-r", change }, root)
          if example == "" then
            error("no changes in " .. change .. " to use as the example", 0)
          end
          if not at_empty then
            sh({ "jj", "new" }, root)
          end

          local taken = {}
          for name in sh({ "jj", "workspace", "list", "-T", [[name ++ "\n"]] }, root):gmatch("[^\n]+") do
            taken[name] = true
          end
          local n = 1
          while taken["agent-" .. change .. "-" .. n] do
            n = n + 1
          end
          local slug = change .. "-" .. n
          local name = "agent-" .. slug

          sh({ "jw", "switch", name, "--at", change }, root)
          local ws = sh({ "jw", "path", name }, root)
          local session = uuid4()
          sh({
            "jj", "--repository", ws, "describe", "-m",
            ("agent: %s — %s\n\nagent-base: %s\nagent-base-commit: %s\nagent-session: %s"):format(slug, ask, change, commit, session),
          }, root)

          local prompt = table.concat({
            ask,
            "",
            "I started this change by hand. The diff below is the pattern to follow: apply the same change everywhere else it is needed.",
            scope or "Find the remaining places yourself.",
            "Edit files only. Do not run jj or git. If the project has a build or check command, run it and fix what you broke.",
            "",
            "```diff",
            example,
            "```",
          }, "\n")
          local prompt_file = vim.fn.tempname()
          vim.fn.writefile(vim.split(prompt, "\n", { plain = true }), prompt_file)

          local task = require("overseer").new_task({
            name = "agent:" .. slug,
            cmd = ("claude -p --session-id %s --permission-mode acceptEdits < %s"):format(session, vim.fn.shellescape(prompt_file)),
            cwd = ws,
            components = { "on_exit_set_status", "on_complete_notify" },
          })
          task:start()
          tasks[name] = task
          vim.notify("agent: handed off to " .. name)
        end))
      end

      local function runs(root)
        local list = {}
        local out = sh({ "jj", "workspace", "list", "-T", [[name ++ "\t" ++ target.change_id().short(8) ++ "\n"]] }, root)
        for line in out:gmatch("[^\n]+") do
          local name, change = line:match("^(agent%-%S+)\t(%S+)$")
          if name then
            local desc = sh({ "jj", "log", "--no-graph", "-r", change, "-T", "description" }, root)
            local task = tasks[name]
            table.insert(list, {
              name = name,
              change = change,
              ws = sh({ "jw", "path", name }, root),
              title = desc:match("^[^\n]*"),
              base = desc:match("agent%-base: (%S+)"),
              base_commit = desc:match("agent%-base%-commit: (%S+)"),
              session = desc:match("agent%-session: (%S+)"),
              task = task and not task:is_disposed() and task or nil,
            })
          end
        end
        return list
      end

      local function forget(run, root)
        if run.task then
          if run.task:is_running() then
            run.task:stop()
          end
          run.task:dispose(true)
        end
        tasks[run.name] = nil
        sh({ "jw", "remove", run.name }, root)
      end

      local actions = {
        review = function(run, root)
          sh({ "jj", "--repository", run.ws, "status" }, root)
          require("jj-review").review_revset(run.change)
        end,
        accept = function(run, root)
          sh({ "jj", "--repository", run.ws, "status" }, root)
          local now = sh({ "jj", "log", "--no-graph", "-r", run.base, "-T", "commit_id.short(12)" }, root)
          if now ~= run.base_commit
            and vim.fn.confirm(run.base .. " was rewritten since the hand-off. Squash anyway?", "&Yes\n&No", 2) ~= 1 then
            return
          end
          sh({ "jj", "squash", "--from", run.change, "--into", run.base, "--use-destination-message" }, root)
          forget(run, root)
          vim.notify("agent: accepted " .. run.name .. " into " .. run.base)
        end,
        discard = function(run, root)
          forget(run, root)
          sh({ "jj", "abandon", run.change }, root)
          vim.notify("agent: discarded " .. run.name)
        end,
        ["take over"] = function(run)
          if run.task and run.task:is_running() then
            run.task:stop()
          end
          -- claude looks sessions up per project directory, so resume from the agent's workspace.
          require("sidekick.config").cli.tools[run.name] = {
            cmd = { "sh", "-c", "cd " .. vim.fn.shellescape(run.ws) .. " && exec claude --resume " .. run.session },
          }
          require("sidekick.cli").toggle({ name = run.name, focus = true })
        end,
        output = function(run)
          run.task:open_output("float")
        end,
      }

      local function pick_run()
        local root = sh({ "jj", "workspace", "root" })
        local list = runs(root)
        if #list == 0 then
          return vim.notify("agent: no runs")
        end
        vim.ui.select(list, {
          prompt = "Agent runs",
          format_item = function(r)
            return ("%-9s %s"):format(r.task and r.task.status or "-", r.title)
          end,
        }, guarded(function(run)
          if not run then
            return
          end
          local names = { "review", "accept", "discard" }
          if run.session then
            table.insert(names, "take over")
          end
          if run.task then
            table.insert(names, "output")
          end
          vim.ui.select(names, { prompt = run.name }, guarded(function(action)
            if action then
              actions[action](run, root)
            end
          end))
        end))
      end

      local function sweep()
        local root = sh({ "jj", "workspace", "root" })
        local idle = vim.tbl_filter(function(r)
          return not (r.task and r.task:is_running())
        end, runs(root))
        if #idle == 0 then
          return vim.notify("agent: nothing to sweep")
        end
        if vim.fn.confirm(("Discard %d finished agent run(s)?"):format(#idle), "&Yes\n&No", 2) ~= 1 then
          return
        end
        for _, run in ipairs(idle) do
          guarded(actions.discard)(run, root)
        end
      end

      vim.keymap.set("n", "<leader>ah", guarded(hand_off), { desc = "Hand off rest of change to agent" })
      vim.keymap.set("x", "<leader>ah", guarded(function()
        local root = sh({ "jj", "workspace", "root" })
        local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
        local first = math.min(vim.fn.line("v"), vim.fn.line("."))
        local path = vim.api.nvim_buf_get_name(0)
        local scope = ("Only change this region, %s:%d:\n%s"):format(vim.fs.relpath(root, path) or path, first, table.concat(lines, "\n"))
        vim.cmd("normal! " .. vim.keycode("<Esc>"))
        hand_off(scope)
      end), { desc = "Hand off selection to agent" })
      vim.keymap.set("n", "<leader>aH", guarded(function()
        local root = sh({ "jj", "workspace", "root" })
        local items = {}
        for _, it in ipairs(vim.fn.getqflist()) do
          if it.bufnr > 0 then
            local path = vim.api.nvim_buf_get_name(it.bufnr)
            table.insert(items, ("%s:%d: %s"):format(vim.fs.relpath(root, path) or path, it.lnum, vim.trim(it.text)))
          end
        end
        if #items == 0 then
          error("quickfix list is empty", 0)
        end
        hand_off("Change exactly these places:\n" .. table.concat(items, "\n"))
      end), { desc = "Hand off quickfix places to agent" })
      vim.keymap.set("n", "<leader>al", guarded(pick_run), { desc = "Agent runs" })
      vim.keymap.set("n", "<leader>aX", guarded(sweep), { desc = "Sweep finished agent runs" })
    end
  '';
}
