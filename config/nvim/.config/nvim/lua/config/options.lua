vim.g.mapleader = " "

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

for _, name in ipairs({ "gzip", "netrw", "netrwPlugin", "tarPlugin", "tutor_mode_plugin", "zipPlugin", "2html_plugin" }) do
  vim.g["loaded_" .. name] = 1
end

local opt = vim.opt

opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 999
opt.sidescrolloff = 8
opt.wrap = false
opt.showmode = false
opt.ruler = false
opt.splitright = true
opt.splitbelow = true
opt.winborder = "rounded"
opt.confirm = true
opt.showtabline = 2
opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true

opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"

opt.undofile = true
opt.virtualedit = "block"
opt.updatetime = 250
opt.timeoutlen = 300

if vim.fn.has("wsl") == 1 and vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 then
  vim.g.clipboard = {
    name = "wsl-wayland",
    copy = { ["+"] = { "wl-copy", "--type", "text/plain" }, ["*"] = { "wl-copy", "--type", "text/plain" } },
    paste = {
      ["+"] = { "sh", "-c", "wl-paste --no-newline 2>/dev/null | tr -d '\\r'" },
      ["*"] = { "sh", "-c", "wl-paste --no-newline 2>/dev/null | tr -d '\\r'" },
    },
    cache_enabled = 1,
  }
end

vim.schedule(function()
  if vim.fn.has("clipboard") == 1 then opt.clipboard = "unnamedplus" end
end)
