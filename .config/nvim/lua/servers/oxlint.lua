vim.lsp.enable("oxlint")
vim.lsp.enable("oxfmt")

vim.lsp.config("oxfmt", {
	cmd = function(dispatchers, config)
		local root = config.root_dir or vim.fn.getcwd()
		local local_vp = root .. "/node_modules/.bin/vp"
		local cmd = vim.fn.executable(local_vp) == 1 and { local_vp, "fmt", "--lsp" } or { "oxfmt", "--lsp" }
		return vim.lsp.rpc.start(cmd, dispatchers)
	end,
	root_markers = { "vite.config.ts", "vite.config.js", ".oxfmtrc.json", "oxfmt.config.ts", "package.json" },
	init_options = {
		settings = {
			["fmt.configPath"] = "vite.config.ts", -- No leading './'
		},
	},
})
