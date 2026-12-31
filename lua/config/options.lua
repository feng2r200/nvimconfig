vim.g.mapleader = "\\"
vim.g.maplocalleader = " "

vim.g.autoformat = false
vim.g.snacks_animate = false
vim.g.bigfile_size = 1024 * 1024 * 1.5 -- 1.5 MB

-- General
local opt = vim.opt

opt.expandtab = true
opt.number = true
opt.relativenumber = true

opt.title = true
opt.titlestring = "%<%F%=%l/%L - nvim"
opt.textwidth = 80
opt.mouse = "nv"
opt.spelloptions:append("camel")
opt.spelloptions:append("noplainbuffer")
opt.shortmess:append({ W = true, I = true, c = true, C = true })
opt.diffopt:append({ "algorithm:patience", "context:999999" })

if not vim.g.vscode then
  opt.timeoutlen = 500
  opt.ttimeoutlen = 10
end

-- What to save for views and sessions
opt.sessionoptions = "buffers,curdir,folds,globals,help,localoptions,options,resize,tabpages,terminal,winsize,skiprtp"

opt.formatoptions = opt.formatoptions
  - "a" -- Auto formatting is BAD.
  - "t" -- Don't auto format my code. I got linters for that.
  + "c" -- In general, comments respect textwidth.
  + "q" -- Allow formatting comments w/ gq.
  - "o" -- O and o, don't continue comments.
  + "r" -- Do continue when pressing enter.
  + "n" -- Indent past the formatlistpat, not underneath it.
  + "j" -- Auto-remove comments if possible.
  - "2"
opt.formatoptions:append("mB")

opt.breakindent = true
opt.showcmd = false
opt.numberwidth = 2
opt.cmdheight = 0
opt.colorcolumn = "+0"
opt.showtabline = 2
opt.helpheight = 0
opt.winwidth = 30
opt.winminwidth = 1
opt.winheight = 1
opt.winminheight = 1

opt.showbreak = "⤷  "
opt.listchars = {
  tab = "  ",
  extends = "⟫",
  precedes = "⟪",
  conceal = "",
  nbsp = "␣",
  trail = "·",
}
opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
  horiz = "━",
  horizup = "┻",
  horizdown = "┳",
  vert = "┃",
  vertleft = "┫",
  vertright = "┣",
  verthoriz = "╋",
}

vim.g.python3_host_prog = "/opt/homebrew/bin/python3"
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0

vim.g.markdown_recommended_style = 0
vim.g.yaml_indent_multiline_scalar = 1

vim.g.no_gitrebase_maps = 1
vim.g.no_man_maps = 1
vim.g.loaded_sql_completion = 1
vim.g.omni_sql_default_compl_type = "syntax"

-- If sudo, disable swap/backup/undo/shada writing
local USER = vim.env.USER or ""
local SUDO_USER = vim.env.SUDO_USER or ""
if
  SUDO_USER ~= ""
  and USER ~= SUDO_USER
  and vim.env.HOME ~= vim.fn.expand("~" .. USER, true)
  and vim.env.HOME == vim.fn.expand("~" .. SUDO_USER, true)
then
  vim.opt_global.modeline = false
  vim.opt_global.undofile = false
  vim.opt_global.swapfile = false
  vim.opt_global.backup = false
  vim.opt_global.writebackup = false
  vim.opt_global.shadafile = "NONE"
end

vim.filetype.add({
  extension = {
    mdx = "markdown.mdx",
    gotmpl = "gotmpl",
  },
  filename = {
    Brewfile = "ruby",
    justfile = "just",
    Justfile = "just",
    [".buckconfig"] = "toml",
    [".flowconfig"] = "ini",
    [".jsbeautifyrc"] = "json",
    [".jscsrc"] = "json",
    [".watchmanconfig"] = "json",
    ["dev-requirements.txt"] = "requirements",
    ["helmfile.yaml"] = "yaml",
    ["todo.txt"] = "todotxt",
    ["yarn.lock"] = "yaml",
  },
  pattern = {
    ["%.config/git/users/.*"] = "gitconfig",
    ["%.kube/config"] = "yaml",
    [".*%.js%.map"] = "json",
    [".*%.postman_collection"] = "json",
    ["Jenkinsfile.*"] = "groovy",
    ["requirements-.*%.txt"] = "requirements",
    [".*/templates/.*%.ya?ml"] = "helm",
    [".*/templates/.*%.tpl"] = "helm",
    ["helmfile.*%.ya?ml"] = "helm",
    [".*/inventory/.*%.ini"] = "ansible_hosts",
  },
})

opt.virtualedit = "block"
opt.confirm = true
opt.conceallevel = 2
opt.signcolumn = "yes"
opt.spelllang = { "en" }
opt.updatetime = 200

-- Only set clipboard if not in SSH so OSC 52 works automatically
opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus"

opt.completeopt = "menu,menuone,noselect"
opt.wildmode = "longest:full,full"

opt.tabstop = 2
opt.smartindent = true
opt.shiftwidth = 2
opt.shiftround = true

opt.undofile = true
opt.undolevels = 10000
opt.writebackup = false

-- Searching
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "nosplit"
opt.jumpoptions = "view"

-- Formatting
opt.wrap = false
opt.linebreak = true

opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep"

-- Editor UI
opt.termguicolors = true
opt.showmode = false
opt.laststatus = 3
opt.scrolloff = 4
opt.sidescrolloff = 8
opt.ruler = false
opt.list = true
opt.foldlevel = 99
opt.cursorline = true
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"

opt.pumblend = 10
opt.pumheight = 10
opt.winborder = "rounded"
opt.pumborder = "rounded"
opt.exrc = true

opt.smoothscroll = true
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""
opt.statuscolumn = [[%!v:lua.require'snacks.statuscolumn'.get()]]
