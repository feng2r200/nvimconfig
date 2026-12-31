return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {
      ui = {
        border = "rounded",
      },
    },
  },

  {
    "b0o/SchemaStore.nvim",
    lazy = true,
    version = false,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "b0o/SchemaStore.nvim",
    },
    config = function()
      local icons = require("util.icons")

      vim.diagnostic.config({
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        virtual_text = false,
        virtual_lines = { current_line = true },
        float = {
          border = "rounded",
          source = true,
        },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
            [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
            [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
            [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
          },
        },
      })

      vim.lsp.document_color.enable(true, nil, { style = "virtual" })
      vim.lsp.linked_editing_range.enable(true)

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_blink, blink = pcall(require, "blink.cmp")
      if ok_blink and type(blink.get_lsp_capabilities) == "function" then
        capabilities = vim.tbl_deep_extend("force", capabilities, blink.get_lsp_capabilities())
      end

      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "basedpyright",
          "ruff",
          "gopls",
          "marksman",
          "vtsls",
          "jsonls",
          "yamlls",
          "taplo",
          "bashls",
          "dockerls",
          "docker_compose_language_service",
          "helm_ls",
          "ansiblels",
          "sqlls",
        },
        automatic_enable = {
          exclude = { "jdtls", "rust_analyzer", "bacon_ls" },
        },
      })

      local function execute_command(client, command)
        return client:request("workspace/executeCommand", command, nil, 0)
      end

      local function setup_vtsls_move_refactoring(client)
        client.commands["_typescript.moveToFileRefactoring"] = function(command)
          ---@type string, string, lsp.Range
          local action, uri, range = unpack(command.arguments)

          local function move(newf)
            client:request("workspace/executeCommand", {
              command = command.command,
              arguments = { action, uri, range, newf },
            })
          end

          local fname = vim.uri_to_fname(uri)
          client:request("workspace/executeCommand", {
            command = "typescript.tsserverRequest",
            arguments = {
              "getMoveToRefactoringFileSuggestions",
              {
                file = fname,
                startLine = range.start.line + 1,
                startOffset = range.start.character + 1,
                endLine = range["end"].line + 1,
                endOffset = range["end"].character + 1,
              },
            },
          }, function(_, result)
            if not result or not result.body or not result.body.files then
              return
            end
            ---@type string[]
            local files = result.body.files
            table.insert(files, 1, "Enter new path...")
            vim.ui.select(files, {
              prompt = "Select move destination:",
              format_item = function(f)
                return vim.fn.fnamemodify(f, ":~:.")
              end,
            }, function(f)
              if f and f:find("^Enter new path") then
                vim.ui.input({
                  prompt = "Enter move destination:",
                  default = vim.fn.fnamemodify(fname, ":h") .. "/",
                  completion = "file",
                }, function(newf)
                  if newf then
                    move(newf)
                  end
                end)
              elseif f then
                move(f)
              end
            end)
          end)
        end
      end

      local function source_code_action(only)
        return function()
          vim.lsp.buf.code_action({
            apply = true,
            context = {
              only = { only },
              diagnostics = {},
            },
          })
        end
      end

      local augroup = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = augroup,
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client then
            return
          end
          local buf = ev.buf
          local function map(mode, lhs, rhs, desc, extra)
            local opts = vim.tbl_extend("force", { buffer = buf, desc = desc, silent = true }, extra or {})
            vim.keymap.set(mode, lhs, rhs, opts)
          end

          -- Base buffer-local LSP keymaps
          map("n", "gd", function()
            Snacks.picker.lsp_definitions()
          end, "Goto Definition")
          map("n", "gr", function()
            Snacks.picker.lsp_references()
          end, "References")
          map("n", "gi", function()
            Snacks.picker.lsp_implementations()
          end, "Goto Implementation")
          if #vim.lsp.get_clients({ bufnr = buf, name = "vtsls" }) == 0 then
            map("n", "gD", function()
              Snacks.picker.lsp_declarations()
            end, "Goto Declaration")
          end
          map("n", "cd", vim.lsp.buf.rename, "Rename")
          map("n", "gA", function()
            Snacks.picker.lsp_references()
          end, "References", { nowait = true })
          map("n", "gh", vim.lsp.buf.hover, "Hover")
          map("n", "gH", vim.lsp.buf.signature_help, "Signature Help")
          map({ "n", "x" }, "g.", vim.lsp.buf.code_action, "Code Action")
          map("n", "<leader>ca", source_code_action("source"), "Source Action")
          map("n", "<leader>cli", function()
            Snacks.picker.lsp_incoming_calls()
          end, "Incoming Calls")
          map("n", "<leader>clo", function()
            Snacks.picker.lsp_outgoing_calls()
          end, "Outgoing Calls")

          if client:supports_method("textDocument/documentColor", buf) then
            map("n", "<leader>cC", vim.lsp.document_color.color_presentation, "Color Presentation")
          end

          if client:supports_method("textDocument/codeLens", buf) then
            vim.lsp.codelens.enable(true, { bufnr = buf })
            map("n", "<leader>cL", function()
              vim.lsp.codelens.run()
            end, "Run CodeLens")
          end

          -- Server-specific attach hooks
          if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
            map("n", "<leader>co", source_code_action("source.organizeImports"), "Organize Imports")
          elseif client.name == "gopls" then
            -- Workaround for gopls not advertising semanticTokensProvider
            -- https://github.com/golang/go/issues/54531#issuecomment-1464982242
            if
              client.config
              and client.config.init_options
              and client.config.init_options.semanticTokens
              and not client.server_capabilities.semanticTokensProvider
            then
              local semantic = client.config.capabilities
                and client.config.capabilities.textDocument
                and client.config.capabilities.textDocument.semanticTokens
              if semantic then
                client.server_capabilities.semanticTokensProvider = {
                  full = true,
                  legend = {
                    tokenTypes = semantic.tokenTypes,
                    tokenModifiers = semantic.tokenModifiers,
                  },
                  range = true,
                }
              end
            end
          elseif client.name == "vtsls" then
            setup_vtsls_move_refactoring(client)
            map("n", "gD", function()
              local win = vim.api.nvim_get_current_win()
              local encoding = client.offset_encoding or "utf-16"
              local params = vim.lsp.util.make_position_params(win, encoding)
              client:request("workspace/executeCommand", {
                command = "typescript.goToSourceDefinition",
                arguments = { params.textDocument.uri, params.position },
              }, function(err, result)
                if err then
                  vim.notify(tostring(err), vim.log.levels.ERROR)
                  return
                end
                if result and result[1] then
                  vim.lsp.util.show_document(result[1], encoding, { focus = true })
                else
                  vim.notify("No source definition found", vim.log.levels.INFO)
                end
              end, buf)
            end, "Goto Source Definition")
            map("n", "<leader>cM", source_code_action("source.addMissingImports.ts"), "Add Missing Imports")
            map("n", "<leader>cD", source_code_action("source.fixAll.ts"), "Fix All Diagnostics")
            map("n", "<leader>cV", function()
              execute_command(client, {
                command = "typescript.selectTypeScriptVersion",
                arguments = { vim.api.nvim_buf_get_name(buf) },
              })
            end, "Select TS Workspace Version")
          end
        end,
      })
    end,
  },

  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
        { path = "lazy.nvim", words = { "LazySpec" } },
      },
    },
  },

  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = {
      format_on_save = function(bufnr)
        if vim.b[bufnr].autoformat ~= nil then
          if not vim.b[bufnr].autoformat then
            return
          end
        elseif not vim.g.autoformat then
          return
        end
        return { timeout_ms = 500, lsp_format = "fallback" }
      end,
      formatters = {
        ["markdown-toc"] = {
          condition = function(_, ctx)
            for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
              if line:find("<!%-%- toc %-%->") then
                return true
              end
            end
            return false
          end,
        },
        ["markdownlint-cli2"] = {
          condition = function(_, ctx)
            local diag = vim.tbl_filter(function(d)
              return d.source == "markdownlint"
            end, vim.diagnostic.get(ctx.buf))
            return #diag > 0
          end,
        },
        sqlfluff = {
          condition = function()
            return vim.fn.executable("sqlfluff") == 1
          end,
        },
      },
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_fix", "ruff_format" },
        go = { "goimports", "gofumpt" },
        markdown = { "prettier", "markdownlint-cli2", "markdown-toc" },
        ["markdown.mdx"] = { "prettier", "markdownlint-cli2", "markdown-toc" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        sql = { "sqlfluff" },
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "InsertLeave" },
    opts = {
      linters_by_ft = {
        go = { "golangcilint" },
        dockerfile = { "hadolint" },
        ["yaml.ansible"] = { "ansible_lint" },
        markdown = { "markdownlint-cli2" },
        ["markdown.mdx"] = { "markdownlint-cli2" },
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft

      local linter_cmds = {
        golangcilint = "golangci-lint",
        hadolint = "hadolint",
        ansible_lint = "ansible-lint",
        ["markdownlint-cli2"] = "markdownlint-cli2",
      }

      local group = vim.api.nvim_create_augroup("user_nvim_lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        group = group,
        callback = function()
          local ft = vim.bo.filetype
          local names = lint.linters_by_ft[ft]
          if not names then
            return
          end
          local available = vim.tbl_filter(function(name)
            local cmd = linter_cmds[name] or name
            return vim.fn.executable(cmd) == 1
          end, names)
          if #available > 0 then
            lint.try_lint(available)
          end
        end,
      })
    end,
  },
}
