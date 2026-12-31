local map = vim.keymap.set
local root = require("util.root")

local function unmap(modes, lhs)
  modes = type(modes) == "string" and { modes } or modes
  lhs = type(lhs) == "string" and { lhs } or lhs
  for _, mode in ipairs(modes) do
    for _, l in ipairs(lhs) do
      pcall(vim.keymap.del, mode, l)
    end
  end
end

-- Go to newer/older file buffer through jumplist.
---@param direction 1 | -1
local function jump_buffer(direction)
  local jumplist, curjump = unpack(vim.fn.getjumplist() or { {}, 0 })
  if #jumplist == 0 then
    return
  end
  local cur_buf = vim.api.nvim_get_current_buf()
  local jumpcmd = direction > 0 and "<C-i>" or "<C-o>"
  curjump = curjump + 1
  local searchrange = direction > 0 and vim.fn.range(curjump + 1, #jumplist) or vim.fn.range(curjump - 1, 1, -1)

  for _, i in ipairs(searchrange) do
    local nr = jumplist[i].bufnr
    if nr ~= cur_buf and vim.fn.bufname(nr):find("^%w+://") == nil then
      local n = tostring(math.abs(i - curjump))
      vim.notify("Executing " .. jumpcmd .. " " .. n .. " times")
      local keys = vim.api.nvim_replace_termcodes(jumpcmd, true, true, true)
      vim.cmd.normal({ n .. keys, bang = true })
      break
    end
  end
end

-- Toggle list window.
---@param name "quickfix" | "loclist"
local function toggle_list(name)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_is_valid(win) and vim.fn.win_gettype(win) == name then
      vim.api.nvim_win_close(win, false)
      return
    end
  end

  if name == "loclist" then
    vim.cmd("botright lopen")
  else
    vim.cmd("botright copen")
  end
end

-- Display a list of formatters (Conform + LSP fallback) and apply the selected one.
local function formatter_select()
  local buf = vim.api.nvim_get_current_buf()
  local mode = vim.fn.mode()
  local is_visual = mode == "v" or mode == "V" or mode == "\22"
  local range
  if is_visual then
    local s_pos = vim.fn.getpos("v")
    local e_pos = vim.fn.getpos(".")
    if s_pos[2] > e_pos[2] or (s_pos[2] == e_pos[2] and s_pos[3] > e_pos[3]) then
      s_pos, e_pos = e_pos, s_pos
    end
    local end_line = vim.api.nvim_buf_get_lines(buf, e_pos[2] - 1, e_pos[2], false)[1] or ""
    range = {
      start = { s_pos[2], s_pos[3] - 1 },
      ["end"] = { e_pos[2], e_pos[3] + vim.str_utf_end(end_line, e_pos[3]) },
    }
  end

  local sources = {}
  local ok_conform, conform = pcall(require, "conform")
  if ok_conform then
    for _, fmt in ipairs(conform.list_formatters_for_buffer(buf)) do
      table.insert(sources, {
        kind = "conform",
        name = fmt,
      })
    end
  end

  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    if client:supports_method("textDocument/formatting", buf) then
      table.insert(sources, {
        kind = "lsp",
        name = client.name,
        client_id = client.id,
      })
    end
  end

  local function apply(source)
    if not source then
      return
    end
    if source.kind == "conform" then
      conform.format({
        bufnr = buf,
        formatters = { source.name },
        async = true,
        range = range,
      })
    else
      vim.lsp.buf.format({
        bufnr = buf,
        id = source.client_id,
        async = true,
        range = range,
      })
    end
  end

  if #sources == 1 then
    apply(sources[1])
  elseif #sources > 1 then
    vim.ui.select(sources, {
      prompt = "Select a formatter",
      format_item = function(item)
        return item.name .. " (" .. item.kind .. ")"
      end,
    }, apply)
  else
    vim.notify("No configured formatters for this filetype.", vim.log.levels.WARN)
  end
end

-- Quick directory switcher via zoxide
local function zoxide_pick()
  if vim.fn.executable("zoxide") ~= 1 then
    vim.notify("zoxide not found in PATH", vim.log.levels.WARN)
    return
  end
  vim.system({ "zoxide", "query", "-l" }, { text = true }, function(res)
    vim.schedule(function()
      if res.code ~= 0 then
        vim.notify("zoxide query failed", vim.log.levels.ERROR)
        return
      end
      local dirs = vim.split(res.stdout or "", "\n", { trimempty = true })
      if #dirs == 0 then
        vim.notify("No zoxide directories found", vim.log.levels.INFO)
        return
      end
      vim.ui.select(dirs, { prompt = "Zoxide Directory" }, function(choice)
        if choice and choice ~= "" then
          vim.cmd.tcd(choice)
          Snacks.picker.files({ cwd = choice })
        end
      end)
    end)
  end)
end

-- No-ops & unmaps
map("", "<Space>", "<Nop>", {})
map("", "<C-t>", "<Nop>", {})
unmap("n", { "gra", "gri", "grr", "grn", "grt", "grx" })
unmap("x", "gra")

-- Window navigation fallback when outside tmux
if not vim.env.TMUX then
  map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
  map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
  map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
  map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })
end

-- Pickers (<localleader> = <Space>) -> Snacks.picker
-- stylua: ignore start
map("n", "<localleader><localleader>", function() Snacks.picker.smart() end, { desc = "Smart Find Files" })
map("n", "<localleader>f", function() Snacks.picker.files({ cwd = root.get() }) end, { desc = "Find Files (Root Dir)" })
map("n", "<localleader>F", function() Snacks.picker.files({ cwd = vim.uv.cwd() }) end, { desc = "Find Files (cwd)" })
map("n", "<localleader>g", function() Snacks.picker.grep({ cwd = root.get() }) end, { desc = "Grep (Root Dir)" })
map("n", "<localleader>G", function() Snacks.picker.grep({ cwd = vim.uv.cwd() }) end, { desc = "Grep (cwd)" })
map("n", "<localleader>b", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<localleader>B", function() Snacks.picker.grep_buffers() end, { desc = "Grep Open Buffers" })
map("n", "<localleader>l", function() Snacks.picker.lines() end, { desc = "Buffer Lines" })
map("n", "<localleader>h", function() Snacks.picker.help() end, { desc = "Help Pages" })
map("n", "<localleader>i", function() Snacks.picker.icons() end, { desc = "Icons" })
map("n", "<localleader>j", function() Snacks.picker.jumps() end, { desc = "Jumplist" })
map("n", "<localleader>k", function() Snacks.picker.keymaps() end, { desc = "Keymaps" })
map("n", "<localleader>m", function() Snacks.picker.marks() end, { desc = "Marks" })
map("n", "<localleader>t", function() Snacks.picker.lsp_symbols() end, { desc = "LSP Symbols" })
map("n", "<localleader>T", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "LSP Workspace Symbols" })
map("n", "<localleader>u", function() Snacks.picker.undo() end, { desc = "Undo History" })
map("n", "<localleader>v", function() Snacks.picker.registers() end, { desc = "Registers" })
map("n", "<localleader>x", function() Snacks.picker.recent({ filter = { cwd = true } }) end, { desc = "Recent (cwd)" })
map("n", "<localleader>X", function() Snacks.picker.recent() end, { desc = "Recent" })
map("n", "<localleader>z", zoxide_pick, { desc = "Zoxide Directory" })
map("n", "<localleader>;", function() Snacks.picker.command_history() end, { desc = "Command History" })
map("n", "<localleader>:", function() Snacks.picker.commands() end, { desc = "Commands" })
map("n", "<localleader>p", function() Snacks.picker.projects() end, { desc = "Projects" })
map("n", "<localleader>n", function() Snacks.picker.notifications() end, { desc = "Notifications" })
map("n", "<localleader>r", function() Snacks.picker.resume() end, { desc = "Resume Picker" })
map("n", "<localleader>/", function() Snacks.picker.search_history() end, { desc = "Search History" })
map("n", "<localleader>dd", function() Snacks.picker.lsp_definitions() end, { desc = "LSP Definitions" })
map("n", "<localleader>di", function() Snacks.picker.lsp_implementations() end, { desc = "LSP Implementations" })
map("n", "<localleader>dr", function() Snacks.picker.lsp_references() end, { desc = "LSP References" })
map("n", "<localleader>dt", function() Snacks.picker.lsp_type_definitions() end, { desc = "LSP Type Definitions" })
map("n", "<localleader>sd", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", "<localleader>sD", function() Snacks.picker.diagnostics_buffer() end, { desc = "Buffer Diagnostics" })

-- Tabs & Buffers
map("n", "<A-j>", "<cmd>tabnext<CR>", { desc = "Next Tab" })
map("n", "<A-k>", "<cmd>tabprevious<CR>", { desc = "Previous Tab" })
map("n", "<A-[>", "<cmd>tabprevious<CR>", { desc = "Previous Tab" })
map("n", "<A-]>", "<cmd>tabnext<CR>", { desc = "Next Tab" })
map("n", "<A-{>", "<cmd>-tabmove<CR>", { desc = "Tab Move Backwards" })
map("n", "<A-}>", "<cmd>+tabmove<CR>", { desc = "Tab Move Forwards" })

map("n", "[b", "<cmd>bprevious<CR>", { desc = "Prev Buffer" })
map("n", "]b", "<cmd>bnext<CR>", { desc = "Next Buffer" })
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete Buffer" })
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete Other Buffers" })
map("n", "g<C-i>", function() jump_buffer(1) end, { desc = "Jump to newer buffer" })
map("n", "g<C-o>", function() jump_buffer(-1) end, { desc = "Jump to older buffer" })

-- Selection & Editing
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
map("n", "vsp", "'`['.strpart(getregtype(), 0, 1).'`]'", { expr = true, desc = "Select Paste" })
map("x", "<", "<gv", { desc = "Indent Left and Re-select" })
map("x", ">", ">gv", { desc = "Indent Right and Re-select" })

local function blockwise_force(key)
  local c_v = vim.api.nvim_replace_termcodes("<C-v>", true, false, true)
  local keyseq = {
    I = { v = "<C-v>I", V = "<C-v>^o^I", [c_v] = "I" },
    A = { v = "<C-v>A", V = "<C-v>0o$A", [c_v] = "A" },
    gI = { v = "<C-v>0I", V = "<C-v>0o$I", [c_v] = "0I" },
  }
  return function()
    return keyseq[key][vim.fn.mode()]
  end
end
map("x", "I", blockwise_force("I"), { expr = true, noremap = true, desc = "Blockwise Insert" })
map("x", "gI", blockwise_force("gI"), { expr = true, noremap = true, desc = "Blockwise Insert" })
map("x", "A", blockwise_force("A"), { expr = true, noremap = true, desc = "Blockwise Append" })

map("n", "gco", "o<Esc>Vcx<Esc><cmd>normal gcc<CR>fxa<BS>", { silent = true, desc = "Add Comment Below" })
map("n", "gcO", "O<Esc>Vcx<Esc><cmd>normal gcc<CR>fxa<BS>", { silent = true, desc = "Add Comment Above" })
map({ "i", "n" }, "<Esc>", "<cmd>nohl<CR><Esc>", { desc = "Escape and Clear hlsearch" })
map("n", "<leader>fn", "<cmd>enew<CR>", { desc = "New File" })
map("n", "<leader>fE", function() Snacks.explorer.reveal() end, { desc = "Explorer (Reveal Current File)" })
map("n", "<leader>cr", function() Snacks.rename.rename_file() end, { desc = "Rename File" })
map("n", "<leader>.", function() Snacks.scratch() end, { desc = "Toggle Scratch Buffer" })
map("n", "<leader>S", function() Snacks.scratch.select() end, { desc = "Select Scratch Buffer" })
map("n", "]]", function() Snacks.words.jump(vim.v.count1, true) end, { desc = "Next Reference" })
map("n", "[[", function() Snacks.words.jump(-vim.v.count1, true) end, { desc = "Prev Reference" })

-- Lists & Diagnostics
local function diagnostic_jump(count, severity)
  local severity_int = severity and vim.diagnostic.severity[severity] or nil
  return function()
    vim.diagnostic.jump({ severity = severity_int, count = count })
  end
end
map("n", "]d", diagnostic_jump(1), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_jump(-1), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_jump(1, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_jump(-1, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_jump(1, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_jump(-1, "WARN"), { desc = "Prev Warning" })

map("n", "<leader>xl", function() toggle_list("loclist") end, { desc = "Toggle Location List" })
map("n", "<leader>xq", function() toggle_list("quickfix") end, { desc = "Toggle Quickfix List" })
map("n", "<leader>ce", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "<leader>a", function()
  if vim.bo.filetype ~= "qf" then
    vim.diagnostic.setloclist({ open = false })
  end
  toggle_list("loclist")
end, { desc = "Open Location List" })

-- Formatting (Conform + LSP fallback)
map({ "n", "x" }, "<leader>cf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format" })
map({ "n", "x" }, "<leader>vcf", formatter_select, { desc = "Formatter Select" })

-- Search / Git / Terminal / Undotree
map({ "n", "x" }, "<leader>gg", function() Snacks.picker.grep_word({ cwd = root.get() }) end, { desc = "Visual selection or word (Root Dir)" })
map({ "n", "x" }, "<leader>gG", function() Snacks.picker.grep_word({ cwd = vim.uv.cwd() }) end, { desc = "Visual selection or word (cwd)" })

map("n", "<leader>gd", function() Snacks.picker.git_diff() end, { desc = "Git Diff (Hunks)" })
map("n", "<leader>gs", function() Snacks.picker.git_status() end, { desc = "Git Status" })
map("n", "<leader>gS", function() Snacks.picker.git_stash() end, { desc = "Git Stash" })
map("n", "<leader>gp", function() Snacks.picker.gh_pr() end, { desc = "GitHub Pull Requests" })
map("n", "<leader>gP", function() Snacks.picker.gh_issue() end, { desc = "GitHub Issues" })
map("n", "<leader>gl", function() Snacks.lazygit() end, { desc = "Lazygit" })
map("n", "<leader>gm", function() Snacks.picker.git_log_line() end, { desc = "Git Blame Line" })
map({ "n", "x" }, "<leader>go", function() Snacks.gitbrowse() end, { desc = "Git Browse" })
map("n", "<leader>gb", function() Snacks.git.blame_line() end, { desc = "Git Blame Popup" })

map("n", "<C-/>", function() Snacks.terminal() end, { desc = "Terminal" })
map("n", "<C-_>", function() Snacks.terminal() end, { desc = "which_key_ignore" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Enter Normal Mode" })
map("t", "<C-/>", "<cmd>close<CR>", { desc = "Hide Terminal" })
map("t", "<C-_>", "<cmd>close<CR>", { desc = "which_key_ignore" })

map("n", "<leader>gu", function()
  vim.cmd.packadd("nvim.undotree")
  require("undotree").open()
end, { desc = "Undo Tree" })
-- stylua: ignore end
