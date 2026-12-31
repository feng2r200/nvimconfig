local ensure_installed = {
  "bash",
  "c",
  "css",
  "diff",
  "dockerfile",
  "go",
  "gomod",
  "gosum",
  "gotmpl",
  "gowork",
  "helm",
  "html",
  "java",
  "javascript",
  "jsdoc",
  "json",
  "json5",
  "lua",
  "luadoc",
  "luap",
  "markdown",
  "markdown_inline",
  "ninja",
  "printf",
  "python",
  "query",
  "regex",
  "ron",
  "requirements",
  "rst",
  "rust",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

local indent_exclude = {
  markdown = true,
  ["markdown.mdx"] = true,
  yaml = true,
  ["yaml.ansible"] = true,
  helm = true,
}

return {
  -- Tree-sitter (main branch, Neovim 0.12 native start/fold/indent)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSUpdate", "TSInstall", "TSUninstall" },
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup()

      local installed = {}
      for _, lang in ipairs(ts.get_installed()) do
        installed[lang] = true
      end
      local missing = vim.tbl_filter(function(lang)
        return not installed[lang]
      end, ensure_installed)
      if #missing > 0 then
        ts.install(missing)
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(ev)
          if vim.bo[ev.buf].buftype ~= "" then
            return
          end
          local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(ev.buf))
          if ok and stats and stats.size > 1024 * 1024 then
            return
          end
          if pcall(vim.treesitter.start, ev.buf) then
            if not indent_exclude[ev.match] then
              vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end
        end,
      })
    end,
  },

  -- Treesitter textobjects (main branch API)
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")

      local select_maps = {
        ["af"] = { "@function.outer", "Outer Function" },
        ["if"] = { "@function.inner", "Inner Function" },
        ["ac"] = { "@class.outer", "Outer Class" },
        ["ic"] = { "@class.inner", "Inner Class" },
      }
      for lhs, spec in pairs(select_maps) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          select.select_textobject(spec[1], "textobjects")
        end, { desc = spec[2] })
      end

      local move_maps = {
        ["]f"] = { move.goto_next_start, "@function.outer", "Next Function Start" },
        ["[f"] = { move.goto_previous_start, "@function.outer", "Prev Function Start" },
        ["]c"] = { move.goto_next_start, "@class.outer", "Next Class Start" },
        ["[c"] = { move.goto_previous_start, "@class.outer", "Prev Class Start" },
        ["]a"] = { move.goto_next_start, "@parameter.inner", "Next Parameter Start" },
        ["[a"] = { move.goto_previous_start, "@parameter.inner", "Prev Parameter Start" },
        ["]F"] = { move.goto_next_end, "@function.outer", "Next Function End" },
        ["[F"] = { move.goto_previous_end, "@function.outer", "Prev Function End" },
        ["]C"] = { move.goto_next_end, "@class.outer", "Next Class End" },
        ["[C"] = { move.goto_previous_end, "@class.outer", "Prev Class End" },
        ["]A"] = { move.goto_next_end, "@parameter.inner", "Next Parameter End" },
        ["[A"] = { move.goto_previous_end, "@parameter.inner", "Prev Parameter End" },
      }
      for lhs, spec in pairs(move_maps) do
        vim.keymap.set({ "n", "x", "o" }, lhs, function()
          spec[1](spec[2], "textobjects")
        end, { desc = spec[3] })
      end
    end,
  },

  -- Sticky code context header
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      max_lines = 3,
      trim_scope = "outer",
      mode = "cursor",
    },
  },

  -- Auto close HTML/JSX tags
  {
    "windwp/nvim-ts-autotag",
    event = "InsertEnter",
    opts = {},
  },

  -- Modern matchit and matchparen
  {
    "andymass/vim-matchup",
    event = { "BufReadPost", "BufNewFile" },
    init = function()
      vim.g.matchup_treesitter_enabled = true
      vim.g.matchup_treesitter_include_match_words = true
      vim.g.matchup_matchparen_offscreen = {}
    end,
  },
}
