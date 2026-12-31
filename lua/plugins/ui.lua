return {
  -- Icon provider (mocks nvim-web-devicons)
  {
    "nvim-mini/mini.icons",
    lazy = false,
    opts = {
      file = {
        [".go-version"] = { glyph = "", hl = "MiniIconsBlue" },
      },
      filetype = {
        gotmpl = { glyph = "󰟓", hl = "MiniIconsGrey" },
      },
    },
    config = function(_, opts)
      local icons = require("mini.icons")
      icons.setup(opts)
      icons.mock_nvim_web_devicons()
    end,
  },

  -- Collection of QoL plugins (explorer, picker, terminal, notifier, etc.)
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    keys = {
      {
        "<leader>e",
        function()
          Snacks.explorer({ cwd = require("util.root").get() })
        end,
        desc = "Explorer (Root Dir)",
      },
      {
        "<leader>fe",
        function()
          Snacks.explorer({ cwd = vim.uv.cwd() })
        end,
        desc = "Explorer (cwd)",
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.line_number():map("<leader>un")
          Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle({
            id = "virtual_lines",
            name = "Diagnostic Virtual Lines",
            get = function()
              local vl = vim.diagnostic.config().virtual_lines
              return vl ~= nil and vl ~= false
            end,
            set = function(state)
              vim.diagnostic.config({
                virtual_lines = state and { current_line = true } or false,
              })
            end,
          }):map("<leader>uv")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle({
            id = "codelens",
            name = "LSP CodeLens",
            get = function()
              return vim.lsp.codelens.is_enabled({ bufnr = 0 })
            end,
            set = function(state)
              vim.lsp.codelens.enable(state, { bufnr = 0 })
            end,
          }):map("<leader>ul")
          Snacks.toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal Level" }):map("<leader>uc")
          Snacks.toggle({
            id = "treesitter_context",
            name = "Treesitter Context",
            get = function()
              local ctx = package.loaded["treesitter-context"]
              return ctx ~= nil and ctx.enabled() or false
            end,
            set = function(state)
              local ok, ctx = pcall(require, "treesitter-context")
              if ok then
                if state then
                  ctx.enable()
                else
                  ctx.disable()
                end
              end
            end,
          }):map("<leader>uC")
          Snacks.toggle({
            id = "autoformat",
            name = "Auto Format (Global)",
            get = function()
              return vim.g.autoformat == true
            end,
            set = function(state)
              vim.g.autoformat = state
            end,
          }):map("<leader>uf")
          Snacks.toggle({
            id = "autoformat_buffer",
            name = "Auto Format (Buffer)",
            get = function()
              return vim.b.autoformat == true
            end,
            set = function(state)
              vim.b.autoformat = state
            end,
          }):map("<leader>uF")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.dim():map("<leader>uD")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle.words():map("<leader>uW")
          Snacks.toggle.zen():map("<leader>uz")
          Snacks.toggle.zoom():map("<leader>uZ")
          Snacks.toggle({
            id = "git_signs",
            name = "Git Signs",
            get = function()
              local cfg = package.loaded["gitsigns.config"]
              if cfg and cfg.config then
                return cfg.config.signcolumn
              end
              return true
            end,
            set = function(state)
              local ok, gs = pcall(require, "gitsigns")
              if ok then
                gs.toggle_signs(state)
              end
            end,
          }):map("<leader>htg")
        end,
      })
    end,
    opts = {
      animate = { enabled = false },
      bigfile = { enabled = true, size = 1.5 * 1024 * 1024 },
      bufdelete = { enabled = true },
      dashboard = { enabled = false },
      explorer = { enabled = true },
      gitbrowse = { enabled = true },
      indent = { enabled = true },
      input = { enabled = true },
      lazygit = { enabled = true },
      notifier = { enabled = true },
      picker = {
        actions = {
          trouble_open = function(...)
            local ok, trouble_snacks = pcall(require, "trouble.sources.snacks")
            if ok and trouble_snacks.actions and trouble_snacks.actions.trouble_open then
              return trouble_snacks.actions.trouble_open.action(...)
            end
          end,
        },
        win = {
          input = {
            keys = {
              ["jj"] = { "<esc>", mode = "i" },
              ["sv"] = "edit_split",
              ["sg"] = "edit_vsplit",
              ["st"] = "edit_tab",
              ["."] = "toggle_hidden",
              [","] = "toggle_ignored",
              ["e"] = "qflist",
              ["E"] = "loclist",
              ["K"] = "select_and_prev",
              ["J"] = "select_and_next",
              ["*"] = "select_all",
              ["<c-t>"] = { "trouble_open", mode = { "n", "i" } },
              ["<c-l>"] = { "preview_scroll_right", mode = { "i", "n" } },
              ["<c-h>"] = { "preview_scroll_left", mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
              ["<c-t>"] = "trouble_open",
              ["<c-l>"] = "preview_scroll_right",
              ["<c-h>"] = "preview_scroll_left",
            },
          },
          preview = {
            keys = {
              ["<c-h>"] = "focus_input",
              ["<c-l>"] = "cycle_win",
            },
          },
        },
      },
      quickfile = { enabled = true },
      rename = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = false },
      statuscolumn = { enabled = true },
      terminal = {
        win = { style = "terminal", wo = { winbar = "" } },
      },
      words = { enabled = true },
      zen = {
        toggles = { dim = true, git_signs = true },
        zoom = {
          show = { tabline = false },
          win = { backdrop = true },
        },
      },
    },
  },

  -- Bufferline
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    enabled = not vim.g.started_by_firenvim,
    opts = {
      options = {
        mode = "buffers",
        separator_style = "thin",
        show_close_icon = false,
        show_buffer_close_icons = false,
        always_show_bufferline = true,
        custom_areas = {
          right = function()
            local result = {}
            local root = require("util.root").get()
            if root and root ~= "" then
              table.insert(result, {
                text = "%#BufferLineTab# " .. vim.fn.fnamemodify(root, ":t"),
              })
            end
            if vim.v.this_session ~= "" then
              table.insert(result, { text = "%#BufferLineTab#  " })
            end
            return result
          end,
        },
        offsets = {
          {
            filetype = "snacks_layout_box",
            text = "Explorer",
            highlight = "Directory",
            text_align = "center",
          },
        },
      },
    },
  },

  -- Messages, cmdline and popupmenu UI
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
      },
      messages = {
        view_search = false,
      },
      popupmenu = {
        enabled = false,
      },
      presets = {
        bottom_search = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
      routes = {
        {
          filter = {
            event = "msg_show",
            any = {
              { find = "%d+L, %d+B" },
              { find = "^%d+ changes?; after #%d+" },
              { find = "^%d+ changes?; before #%d+" },
              { find = "^Hunk %d+ of %d+$" },
              { find = "^%d+ fewer lines;?" },
              { find = "^%d+ more lines?;?" },
              { find = "^%d+ line less;?" },
              { find = "^Already at newest change" },
              { kind = "wmsg" },
              { kind = "emsg", find = "E486" },
              { kind = "quickfix" },
            },
          },
          view = "mini",
        },
      },
      cmdline = {
        view = "cmdline",
      },
    },
  },
}
