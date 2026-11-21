return {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = {
		"MunifTanjim/nui.nvim",
	},
	opts = {
		routes = {
			{
				filter = { event = "msg_showmode" },
				opts = { skip = true },
			},
			{
				-- supermaven-nvim warns about missing nvim-cmp, but we use
				-- blink-cmp-supermaven, so the nvim-cmp source is not needed.
				filter = {
					event = "notify",
					find = "nvim-cmp is not available",
				},
				opts = { skip = true },
			},
		},
		messages = {
			view = "mini",
			view_error = "notify",
			view_warn = "notify",
		},
		lsp = {
			override = {
				["vim.lsp.util.convert_input_to_markdown_lines"] = true,
				["vim.lsp.util.stylize_markdown"] = true,
				["cmp.entry.get_documentation"] = false,
			},
		},
		presets = {
			bottom_search = true,
			command_palette = true,
			long_message_to_split = true,
			inc_rename = false,
			lsp_doc_border = false,
		},
	},
}
