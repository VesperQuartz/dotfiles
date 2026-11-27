return {
	"stevearc/conform.nvim",
	event = "BufReadPre",
	keys = {
		{
			"<leader>l",
			function()
				require("conform").format({ async = true })
			end,
			mode = "",
			desc = "[F]ormat buffer",
		},
	},
	opts = {
		notify_on_error = false,
		format_on_save = {
			timeout_ms = 3000,
			lsp_format = "fallback",
		},
		default_format_opts = {
			lsp_format = "fallback",
			filter = function(client)
				return client.name ~= "tsc"
			end,
		},
		formatters_by_ft = {
			http = { "kulala" },
			lua = { "stylua" },
			awk = { "awk" },
			go = { "gofmt" },
			css = { "biome" },
			jsonc = { "biome" },
			javascript = { "oxfmt" },
			javascriptreact = { "oxfmt" },
			typescript = { "oxfmt" },
			typescriptreact = { "oxfmt" },
			json = { "oxfmt" },
			vue = { "oxfmt" },
			typst = {}, -- Uses default_format_opts.lsp_format = "fallback"
			rust = { "rustfmt", "dioxus" },
			proto = { "buf" },
			tex = { "latexindent" },
			caddyfile = { "caddy" },
			xml = { "xmllint" },
			solidity = { "forge_fmt" },
			python = { "black" },
			["_"] = { "trim_whitespace" },
		},
	},
	config = function(_, opts)
		local util = require("conform.util")

		opts.formatters = {
			oxfmt = {
				command = "./node_modules/.bin/vp",
				args = { "fmt", "--stdin-filepath", "$FILENAME" },
			},
			kulala = {
				command = "kulala-fmt",
				args = { "format", "$FILENAME" },
				stdin = false,
			},
			vp_fmt = {
				command = util.from_node_modules("vp"),
				args = { "fmt", "--stdin-filepath", "$FILENAME" },
				stdin = true,
				cwd = util.root_file({ "vite.config.ts", "vite.config.js", "package.json", ".git" }),
			},
			latexindent = {
				prepend_args = { "-w" },
			},
			xmllint = {
				prepend_args = { "--tabs" },
			},
			dioxus = {
				command = "dx",
				args = { "fmt", "--file", "$FILENAME" },
				stdin = false,
				require_cwd = true,
				cwd = util.root_file({ "Dioxus.toml" }),
			},
		}

		require("conform").setup(opts)

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "json",
			callback = function(ev)
				vim.bo[ev.buf].formatprg = "jq"
			end,
		})
	end,
}
