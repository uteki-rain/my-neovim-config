-- Load my tiny convenience library
vv = require("vv")
vvn = vv.nvim

-- Bootstrap lazy.nvim
local setter_upper = require("config.lazy")

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vv.tbl.up(vim.g, {
  mapleader = " ",
  maplocalleader = "\\",
})

vv.tbl.up(vim.opt, {
  compatible = false,

  -- appearance
  nu = true, rnu = true,
  cc = "80,+0", cursorline = true, cursorlineopt = "number",
  list = true, lcs = "tab:| ›,trail:·,nbsp:⊕",

  -- editor options
  backspace = "indent,start,eol",
  ts = 4, sts = 4, sw = 4, et = true, ai = true,
  timeoutlen = 1000, ttimeoutlen = 5,
  mouse = "nvc", -- default is "nvi"
  scrolloff = 2, -- behavior adjusted with scrollEOF.nvim plugin

  -- search options
  incsearch = true,
  hls = true,

  -- autocomplete options
  history = 2000,
  completeopt = "longest,menuone", wildmode = "longest:full",
})

vim.diagnostic.config {
  severity_sort = true,
}

setter_upper()

-- keymaps
vim.keymap.set("c", "%%", [[getcmdtype() == ':' ? expand('%:h').'/' : '%%']], { expr = true })
vv.map(vim.keymap.set, {"", "i"}, {"<Up>", "<Down>", "<Left>", "<Right>"}, {"<Nop>"})
vim.keymap.set("n", "<Leader>i", vv.cur(vvn.indent_bycount, false))
vim.keymap.set("n", "<Leader>I", vv.cur(vvn.indent_bycount, true))
vim.keymap.set("n", "<Leader>E", vim.diagnostic.open_float)

vim.cmd [[
filetype plugin indent on
colo ayu
]]
