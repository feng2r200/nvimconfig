-- Ansible buffer-local settings (yaml.ansible)

-- Treat '.' as part of keyword for ansible modules (e.g. ansible.builtin.copy)
vim.opt_local.iskeyword:append(".")

local undo_parts = {}
if vim.b.undo_ftplugin and vim.b.undo_ftplugin ~= "" then
  table.insert(undo_parts, vim.b.undo_ftplugin)
end
table.insert(undo_parts, "setlocal iskeyword<")

if vim.fn.executable("ansible-doc") == 1 then
  vim.keymap.set("n", "<leader>K", function()
    local word = vim.fn.shellescape(vim.fn.expand("<cword>"))
    vim.cmd("vertical split | terminal PAGER=cat ansible-doc " .. word)
    vim.bo.filetype = "man"
    vim.cmd("wincmd p")
  end, { buffer = 0, desc = "Ansible Doc" })
  table.insert(undo_parts, "sil! nunmap <buffer> <leader>K")
end

vim.b.undo_ftplugin = table.concat(undo_parts, " | ")
