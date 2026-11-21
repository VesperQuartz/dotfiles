local fzf = require("fzf-lua")

vim.cmd([[
  augroup YankHighlight
    autocmd!
    autocmd TextYankPost * silent! lua vim.hl.on_yank()
  augroup end
]])

vim.cmd([[ autocmd BufRead,BufNewFile *.org set filetype=org ]])
vim.cmd([[ autocmd BufRead,BufNewFile *.caddy set filetype=caddy ]])
vim.cmd([[
autocmd BufWinLeave *.* mkview
autocmd BufWinEnter *.* silent! loadview
]])

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("EnableTreesitterHighlighting", { clear = true }),
	desc = "Try to enable tree-sitter syntax highlighting",
	pattern = "*", -- run on *all* filetypes
	callback = function()
		pcall(function()
			vim.treesitter.start()
		end)
	end,
})

vim.api.nvim_create_user_command("OpenPdf", function()
	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath:match("%.typ$") then
		local pdf_path = filepath:gsub("%.typ$", ".pdf")

		local opener = vim.uv.os_uname().sysname == "Darwin" and "open" or "xdg-open"
		vim.system({ opener, pdf_path })
	end
end, {})
vim.cmd([[cab cc CodeCompanion]])
vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesActionRename",
	callback = function(event)
		require("snacks").rename.on_rename_file(event.data.from, event.data.to)
	end,
})

vim.api.nvim_create_user_command("FzfFilesOrCreate", function()
	fzf.files({
		prompt = "FilesOrCreate> ",
		actions = {
			-- Bind Ctrl-e to grab your typed text and open it as a new file
			["ctrl-n"] = function(_, opts)
				-- This safely extracts the exact string currently typed into the fzf prompt
				local last_query = opts.last_query or fzf.config.__resume_data.last_query

				if last_query and last_query ~= "" then
					vim.cmd("edit " .. last_query)
				else
					print("Error: Search query is empty. Type a file name first!")
				end
			end,
		},
	})
end, {})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)

		if not client then
			return
		end
		-- TS7's native tsc LSP panics on completion trigger characters
		-- (isValidTrigger). Strip them so completion only fires on keywords.
		if client.name == "tsc" then
			local ok, provider = pcall(function()
				return client.server_capabilities.completionProvider
			end)
			if ok and provider then
				provider.triggerCharacters = {}
			end
			-- Other servers on the buffer (emmet, tailwindcss) can still forward
			-- trigger chars to tsc. Force Invoked so tsc never sees one.
			local orig_request = client.request
			client.request = function(self, method, params, handler, bufnr)
				if method == "textDocument/completion" and type(params) == "table" and params.context then
					params.context = { triggerKind = 1 }
				end
				return orig_request(self, method, params, handler, bufnr)
			end
		elseif client.name == "emmet_language_server" then
			-- nvim-emmet handles expansion; strip its trigger chars so blink
			-- does not fire a completion round on every keystroke.
			local ok, provider = pcall(function()
				return client.server_capabilities.completionProvider
			end)
			if ok and provider then
				provider.triggerCharacters = {}
			end
		end
	end,
})

---@param t table<string,string[]> {filetype, patterns[]}
---@return table<string,string>
local function populate_table(t)
	local tmp = {}
	for filetype, files in pairs(t) do
		for _, file in pairs(files) do
			tmp[file] = filetype
		end
	end
	return tmp
end

--defines systemd and podman quadlet filetypes
local ext_patterns = {
	systemd = {
		"service",
		"socket",
		"timer",
		"mount",
		"automount",
		"swap",
		"target",
		"path",
		"slice",
		"scope",
		"device",
	},
	podman = {
		"container",
		"volume",
		"network",
		"kube",
		"pod",
		"build",
		"image",
	},
}

vim.filetype.add({
	extension = populate_table(ext_patterns),
	filename = {},
	pattern = {},
})

vim.lsp.config["systemd_lsp"] = {
	cmd = { os.getenv("HOME") .. "/.local/share/cargo/bin/systemd-lsp" }, -- for linux
	--	cmd = {os.getenv "USERPROFILE".."\\.cargo\\bin\\systemd-lsp"}, -- for windows
	filetypes = { "systemd", "podman" },
}
