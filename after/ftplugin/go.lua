-- Buffer-local Go helpers

vim.api.nvim_buf_create_user_command(0, "JsonToStruct", function(args)
  if vim.fn.executable("json-to-struct") ~= 1 then
    vim.notify("json-to-struct is not installed in PATH", vim.log.levels.WARN)
    return
  end
  local range = args.line1 .. "," .. args.line2
  local fname = vim.api.nvim_buf_get_name(0)
  local name = vim.fn.shellescape(vim.fn.fnamemodify(fname, ":t:r"))
  local pkg = vim.fn.shellescape(vim.fn.fnamemodify(fname, ":h:t:r"))
  vim.cmd(range .. " !json-to-struct -name " .. name .. " -pkg " .. pkg)
end, { bar = true, nargs = 0, range = true, desc = "Convert JSON selection to Go struct" })

local undo = vim.b.undo_ftplugin or ""
if undo ~= "" then
  undo = undo .. " | "
end
vim.b.undo_ftplugin = undo .. "delcommand JsonToStruct"
