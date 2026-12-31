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
              ["<c-l>"] = { "preview_scroll_right", mode = { "i", "n" } },
              ["<c-h>"] = { "preview_scroll_left", mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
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
        toggles = { git_signs = true },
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
      presets = {
        bottom_search = true,
        command_palette = true,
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
