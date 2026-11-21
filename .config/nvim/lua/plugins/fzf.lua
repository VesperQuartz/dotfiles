return {
	"ibhagwan/fzf-lua",
	cmd = "FzfLua",
	dependencies = { "echasnovski/mini.icons" },
	opts = {
		oldfiles = {
			include_current_session = true,
		},
		keymap = {
			fzf = {
				["ctrl-q"] = "select-all+accept",
			},
		},
		ui = {
			select = true, -- This registers FzfLua as the vim.ui.select backend
		},
		files = {
			cmd = 'rg --files --hidden --glob "!.git/*" --glob "!node_modules*"',
		},
	},
	keys = {
		{
			"<leader>st",
			function()
				require("fzf-lua").grep_project({ search = "TODO|FIXME|FIX|HACK|PERF|NOTE|WARN|XXX" })
			end,
			desc = "Todo",
		},
		{
			"<leader>sT",
			function()
				require("fzf-lua").grep_project({ search = "TODO|FIX|FIXME" })
			end,
			desc = "Todo/Fix/Fixme",
		},
	},
}
