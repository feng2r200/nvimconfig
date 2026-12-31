local M = {}

local plugin_icons = {
  checkhealth = { "󰓙 ", "Health" },
  ["grug-far"] = { "󰥩 ", "Grug FAR" },
  help = { "󰋖 ", "Help" },
  lazy = { "󰒲 ", "Lazy.nvim" },
  loclist = { "󰂖 ", "Location List" },
  man = { "󰈙 ", "Man" },
  mason = { "󰈏 ", "Mason" },
  qf = { " ", "Quickfix List" },
  quickfix = { " ", "Quickfix List" },
  snacks_explorer = { " ", "Explorer" },
  snacks_picker_list = { "󰋱 ", "Picker" },
  terminal = { " " },
  trouble = { " ", "Trouble" },
  Trouble = { " ", "Trouble" },
  undotree = { "󰃢 ", "Undotree" },
}

local cache_keys = {
  "statusline_cache_trails",
  "statusline_cache_charcount",
}

local function format_count(count)
  return tostring(count):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function visual_mode()
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode:byte() == 22 then
    return mode
  end
end

-- Clear cached values when buffer file changes.
vim.api.nvim_create_autocmd({ "BufReadPost", "BufFilePost", "BufNewFile", "BufWritePost" }, {
  group = vim.api.nvim_create_augroup("User_statusline", { clear = true }),
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then
      return
    end
    for _, cache_key in ipairs(cache_keys) do
      pcall(vim.api.nvim_buf_del_var, event.buf, cache_key)
    end
  end,
})

---@return fun(): string
function M.plugin_title()
  return function()
    local bufname = vim.api.nvim_buf_get_name(0)
    if #bufname < 1 and #vim.bo.buftype < 1 then
      return "N/A"
    end

    local msg = ""
    local ft = vim.bo.filetype
    local plugin_type = ft == "qf" and vim.fn.win_gettype() or ft
    local entry = plugin_icons[plugin_type]
    if entry then
      for _, part in ipairs(entry) do
        msg = msg .. " " .. part
      end
      if #entry < 2 then
        msg = msg .. bufname
      end
    else
      msg = bufname
    end
    return (msg:gsub("%%", "%%%%"))
  end
end

---@param opts? { separator?: string }
---@return fun(): string
function M.filemedia(opts)
  opts = vim.tbl_extend("force", {
    separator = "  ",
  }, opts or {})
  return function()
    local parts = {}
    if vim.bo.fileformat ~= "" and vim.bo.fileformat ~= "unix" then
      table.insert(parts, vim.bo.fileformat)
    end
    if vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8" then
      table.insert(parts, vim.bo.fileencoding)
    end
    if vim.bo.filetype ~= "" then
      table.insert(parts, vim.bo.filetype)
    end
    return table.concat(parts, opts.separator)
  end
end

---@param opts? { label?: string, selection_label?: string }
---@return fun(): string
function M.charcount(opts)
  opts = vim.tbl_extend("force", {
    label = "chars",
    selection_label = "sel chars",
  }, opts or {})
  return function()
    local mode = visual_mode()
    if mode ~= nil then
      local ok, lines = pcall(vim.fn.getregion, vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
      if ok and #lines > 0 then
        return format_count(vim.fn.strchars(table.concat(lines, "\n"))) .. " " .. opts.selection_label
      end
    end

    local cache_key = "statusline_cache_charcount"
    local changedtick = vim.api.nvim_buf_get_changedtick(0)
    local cache_ok, cache = pcall(vim.api.nvim_buf_get_var, 0, cache_key)
    if cache_ok and type(cache) == "table" and cache.changedtick == changedtick then
      return cache.value
    end

    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local count = vim.fn.strchars(table.concat(lines, "\n"))
    local msg = format_count(count) .. " " .. opts.label
    vim.api.nvim_buf_set_var(0, cache_key, {
      changedtick = changedtick,
      value = msg,
    })
    return msg
  end
end

-- Detect trailing whitespace and cache result per buffer.
---@param opts? { icon?: string }
---@return fun(): string
function M.trails(opts)
  opts = vim.tbl_extend("force", {
    icon = "␣",
  }, opts or {})
  return function()
    local cache_key = "statusline_cache_trails"
    local cache_ok, cache = pcall(vim.api.nvim_buf_get_var, 0, cache_key)
    if cache_ok then
      return cache
    end

    local msg = ""
    if not vim.bo.readonly and vim.bo.modifiable and vim.fn.line("$") < 9000 then
      local trailing = vim.fn.search("\\s$", "nw")
      if trailing > 0 then
        msg = opts.icon .. trailing
      end
    end
    vim.api.nvim_buf_set_var(0, cache_key, msg)
    return msg
  end
end

return M
