local function augroup(name)
  return vim.api.nvim_create_augroup("User_" .. name, { clear = true })
end

-- Go to last loc when opening a buffer, see ':h last-position-jump'
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(event)
    local exclude = { "gitcommit", "commit", "gitrebase" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].user_last_loc then
      return
    end
    vim.b[buf].user_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "blame",
    "checkhealth",
    "dbout",
    "gitsigns-blame",
    "grug-far",
    "help",
    "httpResult",
    "lspinfo",
    "man",
    "notify",
    "PlenaryTestPopup",
    "qf",
    "snacks_notif",
    "snacks_win",
    "startuptime",
    "trouble",
    "tsplayground",
    "undotree",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(event.buf) then
        return
      end
      -- Do not overwrite buffer-local q handlers owned by plugins (e.g. snacks_win, trouble).
      for _, km in ipairs(vim.api.nvim_buf_get_keymap(event.buf, "n")) do
        if km.lhs == "q" then
          return
        end
      end
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = "Quit buffer",
      })
    end)
  end,
})

-- Show cursor line only in active normal window
local cursorline_group = augroup("auto_cursorline")
vim.api.nvim_create_autocmd({ "InsertLeave", "WinEnter" }, {
  group = cursorline_group,
  callback = function(event)
    if vim.bo[event.buf].buftype == "" then
      vim.opt_local.cursorline = true
    end
  end,
})
vim.api.nvim_create_autocmd({ "InsertEnter", "WinLeave" }, {
  group = cursorline_group,
  callback = function()
    vim.opt_local.cursorline = false
  end,
})

-- Wrap prose filetypes without spell checking (avoids false positives on CJK text)
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_prose"),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown", "markdown.mdx" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = false
  end,
})

-- Disable undo/swap for transient files and git commit messages
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("undo_disable"),
  pattern = { "/tmp/*", "*.tmp", "*.bak", "COMMIT_EDITMSG", "MERGE_MSG" },
  callback = function(event)
    vim.opt_local.undofile = false
    local name = vim.fn.fnamemodify(event.file, ":t")
    if name == "COMMIT_EDITMSG" or name == "MERGE_MSG" or vim.bo[event.buf].filetype == "gitcommit" then
      vim.opt_local.swapfile = false
    end
  end,
})

-- Disable swap/undo/backup files locally in temp directories or shm
vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPre" }, {
  group = augroup("secure"),
  pattern = {
    "/tmp/*",
    "/private/tmp/*",
    "*/shm/*",
  },
  callback = function()
    vim.opt_local.undofile = false
    vim.opt_local.swapfile = false
    vim.opt_local.backup = false
    vim.opt_local.writebackup = false
  end,
})

-- Check if we need to reload the file when it changed
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Resize splits if window got resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("json_conceal"),
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Create directories when needed, when saving a file (except for URIs "://")
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Open 'man tmux' for word under cursor in tmux config files
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("user_ftplugin_tmux"),
  pattern = "tmux",
  callback = function()
    local function open_doc()
      local cword = vim.fn.expand("<cword>")
      require("man").open_page(0, { silent = true }, { "tmux" })
      vim.fn.search(cword)
    end

    vim.opt_local.iskeyword:append("-")

    vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "")
      .. (vim.b.undo_ftplugin and " | " or "")
      .. "setlocal iskeyword< | silent! nunmap <buffer> gK"

    vim.keymap.set("n", "gK", open_doc, { buffer = 0, desc = "tmux man page" })
  end,
})

-- Async macOS Chinese/English IME auto-switch via macism (strictly UI-only; never runs headless)
local macism_group = vim.api.nvim_create_augroup("user_macism", { clear = true })
local abc_ime = "com.apple.keylayout.ABC"
local prose_ft = {
  markdown = true,
  ["markdown.mdx"] = true,
  text = true,
  gitcommit = true,
}
local prev_ime = nil
local ime_seq = 0
local has_macism = nil

local function macism_enabled()
  if #vim.api.nvim_list_uis() == 0 then
    return false
  end
  if has_macism == nil then
    has_macism = vim.fn.executable("macism") == 1
  end
  return has_macism
end

vim.api.nvim_create_autocmd({ "InsertLeave", "CmdlineLeave", "FocusGained" }, {
  group = macism_group,
  callback = function(ev)
    if not macism_enabled() then
      return
    end
    if ev.event == "FocusGained" and vim.api.nvim_get_mode().mode:sub(1, 1) == "i" then
      return
    end
    ime_seq = ime_seq + 1
    local seq = ime_seq
    vim.system({ "macism" }, { text = true }, function(res)
      if res.code ~= 0 or seq ~= ime_seq then
        return
      end
      local current = vim.trim(res.stdout or "")
      if current == "" then
        return
      end
      prev_ime = current
      if current ~= abc_ime then
        vim.system({ "macism", abc_ime })
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("InsertEnter", {
  group = macism_group,
  callback = function(ev)
    if not macism_enabled() then
      return
    end
    ime_seq = ime_seq + 1
    if not prose_ft[vim.bo[ev.buf].filetype] then
      return
    end
    if prev_ime and prev_ime ~= "" and prev_ime ~= abc_ime then
      vim.system({ "macism", prev_ime })
    end
  end,
})

-- Lazy-load built-in Neovim 0.12 difftool on first :DiffTool invocation
vim.api.nvim_create_user_command("DiffTool", function(opts)
  pcall(vim.api.nvim_del_user_command, "DiffTool")
  vim.cmd.packadd("nvim.difftool")
  if #opts.fargs == 2 then
    require("difftool").open(opts.fargs[1], opts.fargs[2])
  else
    vim.notify("Usage: DiffTool <left> <right>", vim.log.levels.ERROR)
  end
end, { nargs = "*", complete = "file", desc = "Open built-in Neovim difftool" })
