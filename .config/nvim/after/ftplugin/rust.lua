-- Neovim's bundled rust.vim ftplugin overrides these with its 4-space
-- recommended style, so restore the global indent settings.
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2
vim.bo.tabstop = 2
vim.bo.expandtab = false
