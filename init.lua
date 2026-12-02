if vim.fn.has("nvim-0.12") ~= 1 then
  error("This Neovim configuration requires Neovim 0.12.0 or newer.")
end

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- gopls supports Go template files using the gotmpl filetype.
vim.filetype.add({
  extension = {
    gotmpl = "gotmpl",
  },
})

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-- load neovim builtin commands mapping
require('keymapping')

-- Install plugin rockspec dependencies through Lazy.nvim's native package support.
-- The Lumen server provides Neovim-focused binary rocks and avoids the
-- oversized public LuaRocks manifests that caused the previous install failure.
require("lazy").setup(require("plugins"), {
  pkg = {
    enabled = true,
    sources = { "lazy", "rockspec", "packspec" },
  },
  rocks = {
    enabled = true,
    root = vim.fn.stdpath("data") .. "/lazy-rocks",
    server = "https://lumen-oss.github.io/rocks-binaries/",
  },
})

-- load general and plugin settings before applying the selected colorscheme
require("settings")
require("theme")
