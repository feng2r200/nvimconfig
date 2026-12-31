-- Buffer-local Go helpers

local function detect_package_name(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  for _, line in ipairs(lines) do
    local pkg = line:match("^%s*package%s+([%w_]+)")
    if pkg then
      return pkg
    end
  end
  local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":h:t")
  local sanitized = dir:gsub("[^%w_]", ""):lower()
  return sanitized ~= "" and sanitized or "main"
end

vim.api.nvim_buf_create_user_command(0, "JsonToStruct", function(args)
  if vim.fn.executable("json-to-struct") ~= 1 then
    vim.notify("json-to-struct is not installed in PATH", vim.log.levels.WARN)
    return
  end
  local range = args.line1 .. "," .. args.line2
  local fname = vim.api.nvim_buf_get_name(0)
  local name = vim.fn.shellescape(vim.fn.fnamemodify(fname, ":t:r"))
  local pkg = vim.fn.shellescape(detect_package_name(0))
  vim.cmd(range .. " !json-to-struct -name " .. name .. " -pkg " .. pkg)
end, { bar = true, nargs = 0, range = true, desc = "Convert JSON selection to Go struct" })

local function run_gomodifytags(args, remove)
  if vim.fn.executable("gomodifytags") ~= 1 then
    vim.notify("gomodifytags is not installed in PATH", vim.log.levels.WARN)
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local fname = vim.api.nvim_buf_get_name(buf)
  if fname == "" then
    vim.notify("Save the Go buffer before running gomodifytags", vim.log.levels.WARN)
    return
  end

  local tags = (args.args and args.args ~= "") and args.args or "json"
  local content = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
  local archive = string.format("%s\n%d\n%s", fname, #content, content)

  local cmd = {
    "gomodifytags",
    "-file",
    fname,
    "-modified",
    "-format",
    "source",
    remove and "-remove-tags" or "-add-tags",
    tags,
  }
  if args.range > 0 then
    vim.list_extend(cmd, { "-line", args.line1 .. "," .. args.line2 })
  else
    local cursor = vim.api.nvim_win_get_cursor(0)
    local offset = vim.fn.line2byte(cursor[1]) + cursor[2] - 1
    vim.list_extend(cmd, { "-offset", tostring(offset) })
  end

  local out = vim.fn.systemlist(cmd, archive)
  if vim.v.shell_error ~= 0 then
    vim.notify(table.concat(out, "\n"), vim.log.levels.ERROR, { title = "gomodifytags" })
    return
  end

  if out[#out] == "" then
    table.remove(out)
  end

  local view = vim.fn.winsaveview()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, out)
  vim.fn.winrestview(view)
end

vim.api.nvim_buf_create_user_command(0, "GoAddTags", function(args)
  run_gomodifytags(args, false)
end, { nargs = "?", range = true, desc = "Add Go struct tags via gomodifytags" })

vim.api.nvim_buf_create_user_command(0, "GoRmTags", function(args)
  run_gomodifytags(args, true)
end, { nargs = "?", range = true, desc = "Remove Go struct tags via gomodifytags" })

local function run_impl(recv, iface)
  if not recv or recv == "" or not iface or iface == "" then
    return
  end
  local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":h")
  if dir == "" then
    dir = vim.fn.getcwd()
  end
  local out = vim.fn.systemlist({ "impl", "-dir", dir, recv, iface })
  if vim.v.shell_error ~= 0 then
    vim.notify(table.concat(out, "\n"), vim.log.levels.ERROR, { title = "impl" })
    return
  end
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local lines = { "" }
  vim.list_extend(lines, out)
  vim.api.nvim_buf_set_lines(0, row, row, false, lines)
end

vim.api.nvim_buf_create_user_command(0, "GoImpl", function(args)
  if vim.fn.executable("impl") ~= 1 then
    vim.notify("impl is not installed in PATH", vim.log.levels.WARN)
    return
  end
  local fargs = args.fargs
  if #fargs >= 2 then
    local iface = fargs[#fargs]
    local recv = table.concat(fargs, " ", 1, #fargs - 1)
    run_impl(recv, iface)
    return
  end

  vim.ui.input({ prompt = "Receiver (e.g. f *File): " }, function(recv)
    if not recv or recv == "" then
      return
    end
    vim.ui.input({ prompt = "Interface (e.g. io.Reader): " }, function(iface)
      run_impl(recv, iface)
    end)
  end)
end, { nargs = "*", desc = "Generate Go interface stub via impl" })

local undo_parts = {}
if vim.b.undo_ftplugin and vim.b.undo_ftplugin ~= "" then
  table.insert(undo_parts, vim.b.undo_ftplugin)
end
vim.list_extend(undo_parts, {
  "silent! delcommand -buffer JsonToStruct",
  "silent! delcommand -buffer GoAddTags",
  "silent! delcommand -buffer GoRmTags",
  "silent! delcommand -buffer GoImpl",
})
vim.b.undo_ftplugin = table.concat(undo_parts, " | ")
