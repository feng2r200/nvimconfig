return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    init = function()
      vim.g.qf_disable_statusline = true
      vim.g.lualine_laststatus = vim.o.laststatus
      if vim.fn.argc(-1) > 0 then
        vim.o.statusline = " "
      else
        vim.o.laststatus = 0
      end
    end,
    opts = function()
      local icons = require("util.icons")
      local lualine_util = require("util.lualine")
      local root_util = require("util.root")

      local function is_plugin_window()
        return vim.bo.buftype ~= ""
      end

      local function is_file_window()
        return vim.bo.buftype == ""
      end

      local function is_not_prompt()
        return vim.bo.buftype ~= "prompt"
      end

      local function is_min_width(min)
        if vim.o.laststatus > 2 then
          return vim.o.columns > min
        end
        return vim.fn.winwidth(0) > min
      end

      local function select_filetype()
        local filetypes = vim.fn.getcompletion("", "filetype")
        vim.ui.select(filetypes, { prompt = "Select filetype" }, function(choice)
          if choice and choice ~= "" then
            vim.bo.filetype = choice
          end
        end)
      end

      vim.o.laststatus = vim.g.lualine_laststatus

      return {
        options = {
          theme = "auto",
          globalstatus = vim.o.laststatus == 3,
          disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "starter" } },
        },
        extensions = { "man", "lazy" },
        sections = {
          lualine_a = {
            {
              function()
                return "▊"
              end,
              padding = 0,
              separator = "",
              color = function()
                local hl = is_file_window() and "Statement" or "Function"
                return { fg = Snacks.util.color(hl) }
              end,
            },
            {
              padding = { left = 1, right = 0 },
              separator = "",
              cond = is_file_window,
              function()
                if vim.bo.buftype == "" and vim.bo.readonly then
                  return icons.status.filename.readonly
                elseif Snacks and Snacks.zen and Snacks.zen.win and Snacks.zen.win:valid() then
                  return icons.status.filename.zoomed
                end
                return ""
              end,
            },
          },
          lualine_b = {
            {
              "branch",
              cond = is_file_window,
              icon = "",
              padding = 1,
              on_click = function()
                Snacks.picker.git_branches()
              end,
            },
            {
              function()
                local root = root_util.get()
                return root ~= "" and vim.fn.fnamemodify(root, ":t") or ""
              end,
              cond = is_file_window,
              padding = { left = 0, right = 1 },
            },
            {
              lualine_util.plugin_title(),
              padding = { left = 0, right = 1 },
              cond = is_plugin_window,
            },
            {
              function()
                return vim.bo.modified and vim.bo.buftype == "" and icons.status.filename.modified or " "
              end,
              icon_only = true,
              padding = { left = 1, right = 0 },
              cond = is_file_window,
            },
          },
          lualine_c = {
            {
              function()
                return root_util.pretty_path()
              end,
              color = { fg = "#D7D7BC" },
              cond = is_file_window,
            },
            {
              separator = "",
              function()
                if vim.fn.win_gettype() == "loclist" then
                  return vim.fn.getloclist(0, { title = 0 }).title
                end
                return vim.fn.getqflist({ title = 0 }).title
              end,
              cond = function()
                return vim.bo.filetype == "qf"
              end,
              padding = { left = 1, right = 0 },
            },
            {
              lualine_util.trails(),
              cond = is_file_window,
              padding = { left = 1, right = 0 },
              color = function()
                return { fg = Snacks.util.color("Identifier") }
              end,
            },
            {
              "diagnostics",
              symbols = {
                error = icons.status.diagnostics.error,
                warn = icons.status.diagnostics.warn,
                info = icons.status.diagnostics.info,
                hint = icons.status.diagnostics.hint,
              },
            },
            {
              function()
                if vim.v.hlsearch == 0 then
                  return ""
                end
                local ok, result = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 10 })
                if not ok or next(result) == nil or result.current == 0 then
                  return ""
                end
                local denominator = math.min(result.total, result.maxcount)
                return string.format("/%s [%d/%d]", vim.fn.getreg("/"), result.current, denominator)
              end,
              separator = "",
              padding = { left = 1, right = 0 },
            },
          },
          lualine_x = {
            Snacks.profiler.status(),
            {
              "diff",
              symbols = {
                added = icons.status.git.added,
                modified = icons.status.git.modified,
                removed = icons.status.git.removed,
              },
              padding = 1,
              cond = function()
                return is_file_window() and is_min_width(70)
              end,
              source = function()
                local gitsigns = vim.b.gitsigns_status_dict
                if gitsigns then
                  return {
                    added = gitsigns.added,
                    modified = gitsigns.changed,
                    removed = gitsigns.removed,
                  }
                end
              end,
              on_click = function()
                Snacks.picker.git_log_file()
              end,
            },
            {
              function()
                return require("noice").api.status.command.get()
              end,
              cond = function()
                return package.loaded["noice"] and require("noice").api.status.command.has()
              end,
              color = function()
                return { fg = Snacks.util.color("Statement") }
              end,
            },
            {
              function()
                return require("noice").api.status.mode.get()
              end,
              cond = function()
                return package.loaded["noice"] and require("noice").api.status.mode.has()
              end,
              color = function()
                return { fg = Snacks.util.color("Constant") }
              end,
            },
          },
          lualine_y = {
            {
              lualine_util.filemedia(),
              padding = 1,
              cond = function()
                return is_min_width(70)
              end,
              on_click = select_filetype,
            },
            {
              lualine_util.charcount(),
              padding = 1,
              cond = function()
                return is_file_window() and is_min_width(70)
              end,
            },
          },
          lualine_z = {
            {
              function()
                if is_file_window() then
                  return "%l/%2c%4p%%"
                end
                return "%l/%L"
              end,
              cond = is_not_prompt,
              padding = 1,
            },
          },
        },
        inactive_sections = {
          lualine_a = {
            {
              "filetype",
              icon_only = true,
              colored = false,
              separator = "",
              padding = { left = 1, right = 0 },
            },
            {
              function()
                return root_util.pretty_path({ length = 3 })
              end,
              padding = { left = 1, right = 0 },
            },
          },
          lualine_b = {},
          lualine_c = {},
          lualine_x = {},
          lualine_y = {},
          lualine_z = {
            {
              function()
                return vim.bo.filetype
              end,
              cond = is_file_window,
            },
          },
        },
      }
    end,
  },
}
