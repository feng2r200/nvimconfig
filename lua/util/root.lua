local M = {}

---@param path? string
---@return string
local function normalize(path)
  if not path or path == "" then
    return ""
  end
  path = path:gsub("\\", "/")
  if #path > 1 then
    path = path:gsub("/+$", "")
  end
  return path
end

---Resolve workspace root for buffer: LSP -> .git/lua marker -> cwd.
---@param buf? integer
---@return string
function M.get(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local bufname = vim.api.nvim_buf_get_name(buf)
  local real = bufname ~= "" and (vim.uv.fs_realpath(bufname) or bufname) or ""
  real = normalize(real)

  -- 1. LSP clients attached to this buffer
  local roots = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    local ws = client.config and client.config.workspace_folders
    if ws then
      for _, folder in ipairs(ws) do
        local p = normalize(vim.uri_to_fname(folder.uri))
        if p ~= "" and (real == "" or real:sub(1, #p) == p) then
          roots[#roots + 1] = p
        end
      end
    end
    local rd = client.config and client.config.root_dir
    if rd then
      local p = normalize(rd)
      if p ~= "" and (real == "" or real:sub(1, #p) == p) then
        roots[#roots + 1] = p
      end
    end
  end
  if #roots > 0 then
    table.sort(roots, function(a, b)
      return #a > #b
    end)
    return roots[1]
  end

  -- 2. Filesystem root markers
  if real ~= "" then
    local found = vim.fs.root(real, { ".git", "lua" })
    if found then
      return normalize(found)
    end
  end

  -- 3. Fallback to cwd
  return normalize(vim.uv.cwd() or vim.fn.getcwd())
end

---Format current buffer path relative to root, truncating long paths.
---@param opts? { length?: integer, buf?: integer }
---@return string
function M.pretty_path(opts)
  opts = opts or {}
  local length = opts.length or 3
  local buf = opts.buf or vim.api.nvim_get_current_buf()
  local path = normalize(vim.api.nvim_buf_get_name(buf))
  if path == "" then
    return ""
  end

  local root = M.get(buf)
  if root ~= "" and path:sub(1, #root + 1) == root .. "/" then
    path = path:sub(#root + 2)
  else
    path = normalize(vim.fn.fnamemodify(path, ":~"))
  end

  local parts = vim.split(path, "/", { plain = true, trimempty = true })
  if length > 0 and #parts > length then
    local tail = { "…" }
    for i = #parts - length + 1, #parts do
      tail[#tail + 1] = parts[i]
    end
    parts = tail
  end

  return table.concat(parts, "/")
end

return M
