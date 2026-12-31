return {
  -- Python virtualenv selector
  {
    "linux-cultist/venv-selector.nvim",
    ft = "python",
    cmd = "VenvSelect",
    keys = {
      { "<leader>cv", "<cmd>VenvSelect<cr>", ft = "python", desc = "Select Python Venv" },
    },
    opts = {
      options = {
        notify_user_on_venv_activation = true,
      },
    },
  },

  -- Markdown rendering in-buffer
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx" },
    opts = {
      code = {
        sign = false,
        width = "block",
        right_pad = 1,
      },
      heading = {
        sign = false,
        icons = {},
      },
      checkbox = {
        enabled = true,
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)
      Snacks.toggle({
        name = "Render Markdown",
        get = require("render-markdown").get,
        set = require("render-markdown").set,
      }):map("<leader>um")
    end,
  },

  -- Markdown live browser preview
  {
    "iamcco/markdown-preview.nvim",
    ft = "markdown",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = function()
      require("lazy").load({ plugins = { "markdown-preview.nvim" } })
      vim.fn["mkdp#util#install"]()
    end,
    keys = {
      {
        "<leader>cp",
        ft = "markdown",
        "<cmd>MarkdownPreviewToggle<cr>",
        desc = "Markdown Preview",
      },
    },
    config = function()
      vim.cmd([[do FileType]])
    end,
  },

  -- Rust language integration (v8.x)
  {
    "mrcjkb/rustaceanvim",
    version = "^8",
    ft = "rust",
    init = function()
      vim.g.rustaceanvim = {
        server = {
          on_attach = function(_, bufnr)
            local function map(lhs, cmd, desc)
              vim.keymap.set("n", lhs, function()
                vim.cmd.RustLsp(cmd)
              end, { desc = desc, buffer = bufnr, silent = true })
            end

            map("gh", { "hover", "actions" }, "Rust Hover Actions")
            map("<leader>cR", "codeAction", "Rust Code Action")
            map("<leader>cE", "expandMacro", "Rust Expand Macro")
            map("<leader>cO", "openCargo", "Rust Open Cargo.toml")
            map("<leader>cP", "parentModule", "Rust Parent Module")
            map("<leader>cX", "explainError", "Rust Explain Error")
          end,
          default_settings = {
            ["rust-analyzer"] = {
              cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
                buildScripts = {
                  enable = true,
                },
              },
              checkOnSave = true,
              diagnostics = {
                enable = true,
              },
              procMacro = {
                enable = true,
              },
              files = {
                exclude = {
                  ".direnv",
                  ".git",
                  ".jj",
                  ".github",
                  ".gitlab",
                  "bin",
                  "node_modules",
                  "target",
                  "venv",
                  ".venv",
                },
                watcher = "client",
              },
            },
          },
        },
      }
    end,
  },

  -- Cargo.toml dependency management & LSP
  {
    "Saecki/crates.nvim",
    event = "BufRead Cargo.toml",
    opts = {
      completion = {
        crates = {
          enabled = true,
        },
      },
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },

  -- Helm template support for helm_ls
  {
    "qvalentin/helm-ls.nvim",
    ft = "helm",
  },

  -- Ansible syntax & filetype support
  {
    "pearofducks/ansible-vim",
    ft = { "ansible", "ansible_hosts", "yaml.ansible", "jinja2" },
    init = function()
      vim.g.ansible_extra_keywords_highlight = 1
      vim.g.ansible_template_syntaxes = {
        ["*.json.j2"] = "json",
        ["*.(ba)?sh.j2"] = "sh",
        ["*.ya?ml.j2"] = "yaml",
        ["*.xml.j2"] = "xml",
        ["*.conf.j2"] = "conf",
        ["*.ini.j2"] = "ini",
      }
    end,
  },

  -- Java JDTLS integration (setup performed in after/ftplugin/java.lua)
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
  },
}
