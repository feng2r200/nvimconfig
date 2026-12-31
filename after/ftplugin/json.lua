-- Buffer-local JSON helpers powered by jq

if vim.fn.executable("jq") == 1 then
  vim.api.nvim_buf_create_user_command(0, "Jq", function(args)
    local start_line = args.range > 0 and args.line1 - 1 or 0
    local end_line = args.range > 0 and args.line2 or -1
    local input = table.concat(vim.api.nvim_buf_get_lines(0, start_line, end_line, false), "\n")
    local out = vim.fn.systemlist({ "jq", "." }, input)
    if vim.v.shell_error ~= 0 then
      vim.notify(table.concat(out, "\n"), vim.log.levels.ERROR, { title = "jq" })
      return
    end
    vim.api.nvim_buf_set_lines(0, start_line, end_line, false, out)
  end, { range = "%", desc = "Format JSON buffer or range with jq" })

  vim.api.nvim_buf_create_user_command(0, "JqFilter", function(args)
    local input = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
    local out = vim.fn.systemlist({ "jq", args.args }, input)
    if vim.v.shell_error ~= 0 then
      vim.notify(table.concat(out, "\n"), vim.log.levels.ERROR, { title = "jq" })
      return
    end

    vim.cmd("botright new")
    local scratch = vim.api.nvim_get_current_buf()
    vim.bo[scratch].buftype = "nofile"
    vim.bo[scratch].bufhidden = "wipe"
    vim.bo[scratch].swapfile = false
    vim.bo[scratch].filetype = "json"
    vim.api.nvim_buf_set_lines(scratch, 0, -1, false, out)
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = scratch, silent = true, desc = "Close jq output" })
  end, { nargs = 1, desc = "Query JSON buffer with jq expression into scratch split" })

  local undo_parts = {}
  if vim.b.undo_ftplugin and vim.b.undo_ftplugin ~= "" then
    table.insert(undo_parts, vim.b.undo_ftplugin)
  end
  vim.list_extend(undo_parts, {
    "silent! delcommand -buffer Jq",
    "silent! delcommand -buffer JqFilter",
  })
  vim.b.undo_ftplugin = table.concat(undo_parts, " | ")
end
