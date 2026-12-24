vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true

-- Skip providers nothing uses (faster startup, no checkhealth warnings)
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

local o = vim.opt

-- UI
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.termguicolors = true
o.title = true
o.showmode = false -- shown by lualine
o.showmatch = true
o.scrolloff = 10
o.linebreak = true
o.breakindent = true
o.pumheight = 10
o.pumblend = 10
o.winborder = "rounded"
o.list = true -- trailing spaces and nbsp; tabs stay blank (Go, Makefiles)
o.listchars = { tab = "  ", trail = "·", nbsp = "␣" }

-- Editing
o.mouse = "a"
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.undofile = true
o.confirm = true
o.inccommand = "split"

-- Search
o.ignorecase = true
o.smartcase = true
o.grepprg = "rg --vimgrep"

-- Windows
o.splitright = true
o.splitbelow = true

-- Timing
o.updatetime = 250
o.timeoutlen = 300

-- Clipboard: set after startup, the provider lookup is slow
vim.schedule(function()
  o.clipboard = "unnamedplus"
end)

vim.diagnostic.config({
  virtual_text = { prefix = "", spacing = 2 },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = "if_many" },
})
