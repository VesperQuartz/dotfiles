return {
	"saghen/blink.cmp",
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = {
		"joelazar/blink-calc",
		"bydlw98/blink-cmp-env",
		{ "echasnovski/mini.icons", version = false },
		{
			"supermaven-inc/supermaven-nvim",
			dependencies = { "huijiro/blink-cmp-supermaven" },
			opts = {
				-- Inline (ghost text) completion is handled by supermaven-nvim itself;
				-- blink-cmp-supermaven provides the supermaven source for the blink menu.
				disable_keymaps = false,
				keymaps = {
					accept_suggestion = "<Tab>",
					clear_suggestion = "<C-]>",
					accept_word = "<C-j>",
				},
			},
		},
	},

	version = "1.*",
	---@module 'blink.cmp'
	---@type blink.cmp.Config
	opts = {
		keymap = {
			preset = "enter",
			["<S-Tab>"] = { "select_prev", "fallback" },
			["<Tab>"] = { "select_next", "fallback" },
		},

		completion = {
			documentation = { treesitter_highlighting = true, auto_show = true, window = { border = "single" } },
			accept = {
				auto_brackets = {
					enabled = true,
				},
			},
			menu = {
				draw = {
					components = {
						kind_icon = {
							text = function(ctx)
								local kind_icon, _, _ = MiniIcons.get("lsp", ctx.kind)
								if ctx.kind == "Snippet" then
									ctx.label_description = "Snippet"
									return ""
								end
								-- if ctx.kind == "Property" then
								-- 	ctx.label_description = "Assist"
								-- 	return ""
								-- end
								return kind_icon
							end,
							highlight = function(ctx)
								local _, hl, _ = MiniIcons.get("lsp", ctx.kind)
								return hl
							end,
						},
						kind = {
							highlight = function(ctx)
								local _, hl, _ = MiniIcons.get("lsp", ctx.kind)
								return hl
							end,
						},
					},
				},
			},
		},
		cmdline = {
			enabled = true,
			keymap = {
				preset = "inherit",
				["<CR>"] = { "accept_and_enter", "fallback" },
			},
			completion = {
				ghost_text = { enabled = true },
				menu = {
					auto_show = true,
				},
			},
		},

		signature = { window = { border = "single" }, enabled = false },
		sources = {
			default = { "supermaven", "lazydev", "lsp", "buffer", "path", "env", "calc" },
			per_filetype = { codecompanion = { "codecompanion" }, opencode_ask = { "lsp", "buffer" } },
			providers = {
				env = {
					name = "Env",
					module = "blink-cmp-env",
					opts = {
						show_braces = false,
						show_documentation_window = true,
					},
				},
				buffer = {
					min_keyword_length = 5,
					max_items = 5,
				},
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					-- make lazydev completions top priority (see `:h blink.cmp`)
					score_offset = 100,
				},
				supermaven = {
					name = "supermaven",
					module = "blink-cmp-supermaven",
					async = true,
				},
				calc = {
					name = "Calc",
					module = "blink-calc",
				},
				path = {
					module = "blink.cmp.sources.path",
					score_offset = 3,
					fallbacks = { "buffer" },
					opts = {
						trailing_slash = true,
						label_trailing_slash = true,
						get_cwd = function(context)
							return vim.fn.expand(("#%d:p:h"):format(context.bufnr))
						end,
						show_hidden_files_by_default = true,
					},
				},
			},
		},
		fuzzy = { implementation = "lua" },
	},
	opts_extend = { "sources.default" },
}
