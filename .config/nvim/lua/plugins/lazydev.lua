return {
	{
		"folke/lazydev.nvim",
		lazy = false,
		ft = "lua", -- only load on lua files
		opts = {
			library = {
				-- See the configuration section for more details
				-- Load luvit types when the `vim.uv` word is found
				{ path = "luvit-meta/library", words = { "vim%.uv" } },
				{ path = "snacks.nvim", words = { "Snacks" } },
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
				"~/.local/share/nvim/lazy/",
			},
		},
	},
	{ "Bilal2453/luvit-meta", lazy = false }, -- optional `vim.uv` typings
}
