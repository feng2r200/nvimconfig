return {
  -- Search labels and enhanced motions
  {
    "folke/flash.nvim",
    vscode = true,
    opts = {
      modes = {
        search = {
          enabled = false,
        },
      },
    },
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
    },
  },

  -- Keymap popup helper
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    keys = {
      {
        "<leader>bk",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Keymaps (which-key)",
      },
    },
    opts = {
      icons = {
        breadcrumb = "»",
        separator = "󰁔  ",
      },
      delay = function(ctx)
        return ctx.plugin and 0 or 400
      end,
      spec = {
        {
          mode = { "n", "v" },
          { "[", group = "prev" },
          { "]", group = "next" },
          { "g", group = "goto" },
          { "gs", group = "surround" },
          { "z", group = "fold" },
          { "<Space>", group = "+picker" },
          { "<Space>d", group = "+lsp" },
          {
            "<leader>b",
            group = "buffer",
            expand = function()
              return require("which-key.extras").expand.buf()
            end,
          },
          { "<leader>c", group = "code" },
          { "<leader>ch", group = "calls" },
          { "<leader>f", group = "file/find" },
          { "<leader>fw", group = "workspace" },
          { "<leader>g", group = "git" },
          { "<leader>h", group = "hunks", icon = { icon = " ", color = "red" } },
          { "<leader>ht", group = "toggle" },
          { "<leader>m", group = "tools" },
          { "<leader>md", group = "diff" },
          { "<leader>s", group = "search" },
          { "<leader>sr", desc = "Search and Replace" },
          { "<leader>sn", group = "noice" },
          { "<leader>t", group = "toggle/tools" },
          { "<leader>u", group = "ui", icon = { icon = "󰙵 ", color = "cyan" } },
          { "<leader>x", group = "diagnostics/quickfix", icon = { icon = "󱖫 ", color = "green" } },
          { "gx", desc = "Open with system app" },
        },
      },
    },
  },

  -- Pretty diagnostics and lists
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<Leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics (Trouble)" },
      { "<Leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer Diagnostics (Trouble)" },
      { "<Leader>xs", "<cmd>Trouble symbols toggle<CR>", desc = "Symbols (Trouble)" },
      { "<Leader>xS", "<cmd>Trouble lsp toggle<CR>", desc = "LSP references/definitions/... (Trouble)" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
      {
        "gR",
        function()
          require("trouble").open("lsp_references")
        end,
        desc = "LSP References (Trouble)",
      },
      {
        "[q",
        function()
          if require("trouble").is_open() then
            require("trouble").previous({ skip_groups = true, jump = true })
          else
            local ok, err = pcall(vim.cmd.cprev)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = "Previous Trouble/Quickfix Item",
      },
      {
        "]q",
        function()
          if require("trouble").is_open() then
            require("trouble").next({ skip_groups = true, jump = true })
          else
            local ok, err = pcall(vim.cmd.cnext)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = "Next Trouble/Quickfix Item",
      },
    },
  },

  -- Project-wide search and replace
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    opts = { headerMaxWidth = 80 },
    keys = {
      {
        "<leader>sr",
        mode = { "n", "x" },
        function()
          local grug = require("grug-far")
          local mode = vim.fn.mode()
          if mode == "v" or mode == "V" or mode == "\22" then
            grug.with_visual_selection({ transient = true })
            return
          end
          local ext = vim.bo.buftype == "" and vim.fn.expand("%:e") or ""
          grug.open({
            transient = true,
            prefills = {
              filesFilter = ext ~= "" and "*." .. ext or nil,
            },
          })
        end,
        desc = "Search and Replace",
      },
    },
  },

  -- Highlight and search TODO comments
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = { signs = false },
    keys = {
      {
        "<leader>xt",
        function()
          Snacks.picker.todo_comments()
        end,
        desc = "Todo Comments",
      },
      {
        "<localleader>st",
        function()
          Snacks.picker.todo_comments()
        end,
        desc = "Todo Comments",
      },
    },
  },

  -- Automatic indentation detection
  {
    "nmac427/guess-indent.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },

  -- Sudo read/write
  {
    "lambdalisue/suda.vim",
    cmd = { "SudaRead", "SudaWrite" },
  },

  -- Seamless tmux pane / nvim split navigation
  {
    "aserowy/tmux.nvim",
    cond = function()
      return vim.env.TMUX ~= nil
    end,
    keys = {
      {
        "<C-h>",
        function()
          require("tmux").move_left()
        end,
        desc = "Cursor Move Left",
      },
      {
        "<C-j>",
        function()
          require("tmux").move_bottom()
        end,
        desc = "Cursor Move Bottom",
      },
      {
        "<C-k>",
        function()
          require("tmux").move_top()
        end,
        desc = "Cursor Move Top",
      },
      {
        "<C-l>",
        function()
          require("tmux").move_right()
        end,
        desc = "Cursor Move Right",
      },
      {
        "<C-Left>",
        function()
          require("tmux").resize_left()
        end,
        desc = "Window Resize Left",
      },
      {
        "<C-Down>",
        function()
          require("tmux").resize_bottom()
        end,
        desc = "Window Resize Bottom",
      },
      {
        "<C-Up>",
        function()
          require("tmux").resize_top()
        end,
        desc = "Window Resize Top",
      },
      {
        "<C-Right>",
        function()
          require("tmux").resize_right()
        end,
        desc = "Window Resize Right",
      },
    },
    opts = {
      copy_sync = {
        enable = false,
      },
      navigation = {
        enable_default_keybindings = false,
        persist_zoom = false,
      },
      resize = {
        enable_default_keybindings = false,
        resize_step_x = 2,
        resize_step_y = 2,
      },
    },
  },

  -- Better quickfix window
  {
    "kevinhwang91/nvim-bqf",
    ft = "qf",
    cmd = "BqfAutoToggle",
    event = "QuickFixCmdPost",
    dependencies = {
      { "junegunn/fzf", lazy = true },
    },
    opts = {
      auto_resize_height = true,
      auto_enable = true,
      func_map = {
        tab = "st",
        split = "sv",
        vsplit = "sg",
        stoggleup = "K",
        stoggledown = "J",
        ptoggleitem = "p",
        ptoggleauto = "P",
        ptogglemode = "zp",
        pscrollup = "<C-b>",
        pscrolldown = "<C-f>",
        prevfile = "gk",
        nextfile = "gj",
        prevhist = "<S-Tab>",
        nexthist = "<Tab>",
      },
      preview = {
        auto_preview = true,
        win_height = 12,
        win_vheight = 12,
        delay_syntax = 80,
        border_chars = { "┃", "┃", "━", "━", "┏", "┓", "┗", "┛", "█" },
        should_preview_cb = function(bufnr)
          local bufname = vim.api.nvim_buf_get_name(bufnr)
          local fsize = vim.fn.getfsize(bufname)
          if fsize > 100 * 1024 then
            return false
          elseif bufname:match("^fugitive://") then
            return false
          end
          return true
        end,
      },
    },
    config = function(_, opts)
      require("bqf").setup(opts)
      vim.cmd([[
        hi BqfPreviewBorder guifg=#F2CDCD ctermfg=71
        hi link BqfPreviewRange Search
      ]])
    end,
  },
}
