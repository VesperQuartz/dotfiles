vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim", "MiniIcons", "Snacks", "require" },
			},
			workspace = {
				-- Tell the language server where to find Neovim's runtime files
				library = {
					vim.env.VIMRUNTIME,
				},
			},
		},
	},
})
vim.lsp.enable("lua_ls")
