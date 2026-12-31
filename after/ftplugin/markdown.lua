-- Markdown utilities (UTF-8 / CJK byte-safe)

---@param line string
---@param col0 integer 0-based byte offset
---@return integer|nil s_byte 0-based inclusive
---@return integer|nil e_byte 0-based exclusive
local function cword_byte_span(line, col0)
  local cword = vim.fn.expand("<cword>")
  if cword == "" then
    return nil, nil
  end

  local escaped = "\\V" .. vim.fn.escape(cword, "\\")
  local pos = 0
  local first_after_s, first_after_e

  while pos <= #line do
    local m = vim.fn.matchstrpos(line, escaped, pos)
    local ms, me = m[2], m[3]
    if ms == -1 then
      break
    end
    if ms <= col0 and col0 < me then
      return ms, me
    end
    if not first_after_s and ms >= col0 then
      first_after_s, first_after_e = ms, me
    end
    pos = ms + 1
  end

  return first_after_s, first_after_e
end

-- Surround visual selection or word under cursor with markdown link `[text]()`.
local function link_surround()
  local mode = vim.fn.mode()
  local row, s_byte, e_byte

  if mode == "n" then
    local cursor = vim.api.nvim_win_get_cursor(0)
    row = cursor[1]
    local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
    s_byte, e_byte = cword_byte_span(line, cursor[2])
    if not s_byte or not e_byte then
      return
    end
  elseif mode == "v" or mode == "\22" then
    local region = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
    if #region == 0 then
      return
    end
    if #region > 1 then
      vim.notify("Cannot link across lines", vim.log.levels.ERROR)
      return
    end
    local s_pos, e_pos = region[1][1], region[1][2]
    row = s_pos[2]
    local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
    s_byte = s_pos[3] - 1
    local end_col_1based = e_pos[3]
    e_byte = math.min(#line, end_col_1based + vim.str_utf_end(line, end_col_1based))
    if e_byte <= s_byte then
      return
    end
    local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
    vim.cmd.normal({ esc, bang = true })
  else
    vim.notify("Cannot link across lines", vim.log.levels.ERROR)
    return
  end

  local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
  local text = line:sub(s_byte + 1, e_byte)
  vim.api.nvim_buf_set_text(0, row - 1, s_byte, row - 1, e_byte, { "[" .. text .. "]()" })
  vim.api.nvim_win_set_cursor(0, { row, s_byte + #text + 3 })
  vim.cmd("startinsert")
end

-- CJK-friendly prose formatting options (no hard auto-wrap; safe join & list continuation)
vim.opt_local.formatoptions:remove("t")
vim.opt_local.formatoptions:append("mBro")
vim.opt_local.colorcolumn = ""

-- Toggle Markdown task checkbox on current line, preserving leading indentation.
local function toggle_checkbox()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
  local updated

  if line:match("^%s*[-*+]%s+%[ %]") then
    updated = line:gsub("^(%s*[-*+]%s+)%[ %]", "%1[x]", 1)
  elseif line:match("^%s*[-*+]%s+%[[xX]%]") then
    updated = line:gsub("^(%s*[-*+]%s+)%[[xX]%]", "%1[ ]", 1)
  elseif line:match("^%s*%d+%.%s+%[ %]") then
    updated = line:gsub("^(%s*%d+%.%s+)%[ %]", "%1[x]", 1)
  elseif line:match("^%s*%d+%.%s+%[[xX]%]") then
    updated = line:gsub("^(%s*%d+%.%s+)%[[xX]%]", "%1[ ]", 1)
  elseif line:match("^%s*[-*+]%s+") then
    updated = line:gsub("^(%s*[-*+]%s+)", "%1[ ] ", 1)
  elseif line:match("^%s*%d+%.%s+") then
    updated = line:gsub("^(%s*%d+%.%s+)", "%1[ ] ", 1)
  else
    local indent, rest = line:match("^(%s*)(.*)$")
    updated = indent .. "- [ ] " .. rest
  end

  vim.api.nvim_buf_set_lines(0, row - 1, row, false, { updated })
end

vim.keymap.set({ "n", "x" }, "<C-Return>", link_surround, {
  noremap = true,
  buffer = 0,
  desc = "Surround with Markdown link",
})

vim.keymap.set("n", "<leader>mt", toggle_checkbox, {
  noremap = true,
  buffer = 0,
  silent = true,
  desc = "Toggle Markdown checkbox",
})

vim.api.nvim_buf_create_user_command(0, "InsertToc", function()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local has_toc = false
  for _, line in ipairs(lines) do
    if line:find("<!%-%- toc %-%->") then
      has_toc = true
      break
    end
  end

  if not has_toc then
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(0, row, row, false, { "<!-- toc -->", "", "<!-- tocstop -->" })
  end

  require("conform").format({ bufnr = 0, formatters = { "markdown-toc" } })
end, { desc = "Insert markdown-toc markers and generate TOC" })

local undo_parts = {}
if vim.b.undo_ftplugin and vim.b.undo_ftplugin ~= "" then
  table.insert(undo_parts, vim.b.undo_ftplugin)
end
vim.list_extend(undo_parts, {
  "setlocal formatoptions< colorcolumn<",
  "silent! nunmap <buffer> <C-Return>",
  "silent! xunmap <buffer> <C-Return>",
  "silent! nunmap <buffer> <leader>mt",
  "silent! delcommand -buffer InsertToc",
})
vim.b.undo_ftplugin = table.concat(undo_parts, " | ")
