vim.lsp.config("denols", {
	root_dir = {
		root = "deno.json?",
		exclude = "package.json",
	},
})
vim.lsp.config("jsonls", {
	settings = {
		json = {
			schemas = require("schemastore").json.schemas({
				select = {
					".eslintrc",
					"package.json",
				},
			}),
			validate = { enable = true },
		},
	},
})

-- lspconfig's tsc.lua probes `tsc --version` with vim.system(...):wait(), which BLOCKS
-- nvim's main loop. A broken/slow project-local typescript (e.g. the native 6.x package)
-- makes that probe hang forever -> nvim freezes on every file open. Probe async + timeout.
local tsc_bin_cache = {}
local tsc_probe_timeout = 4000

local function tsc_probe_bins(root, candidates, i, on_dir)
	local bin = candidates[i]
	if not bin then
		vim.notify("tsc: no binary supporting `--lsp` found (requires TypeScript 7.0+)", vim.log.levels.WARN)
		return on_dir(root)
	end
	local done = false
	local proceed = function()
		if done then
			return
		end
		done = true
		tsc_probe_bins(root, candidates, i + 1, on_dir)
	end
	local ok, job = pcall(vim.system, { bin, "--version" }, { text = true }, function(out)
		local version = vim.version.parse(out.stdout or "")
		if out.code == 0 and version ~= nil and version.major >= 7 then
			done = true
			tsc_bin_cache[root] = bin
			return on_dir(root)
		end
		proceed()
	end)
	if not ok or not job then
		return proceed()
	end
	local timer = vim.uv.new_timer()
	timer:start(tsc_probe_timeout, 0, function()
		if done then
			timer:close()
			return
		end
		job:kill(9)
		vim.notify(
			("tsc: version probe for %s timed out after %dms"):format(bin, tsc_probe_timeout),
			vim.log.levels.WARN
		)
		timer:close()
		proceed()
	end)
end

vim.lsp.config("tsc", {
	single_file_support = false,
	cmd = function(dispatchers, config)
		local bin = tsc_bin_cache[(config or {}).root_dir] or "tsc"
		return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
	end,
	root_dir = function(bufnr, on_dir)
		local root_markers = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
		root_markers = vim.fn.has("nvim-0.11.3") == 1 and { root_markers, { ".git" } }
			or vim.list_extend(root_markers, { ".git" })

		local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
		local deno_lock_root = vim.fs.root(bufnr, { "deno.lock" })
		local project_root = vim.fs.root(bufnr, root_markers)
		if deno_lock_root and (not project_root or #deno_lock_root > #project_root) then
			return
		end
		if deno_root and (not project_root or #deno_root >= #project_root) then
			return
		end
		local root = project_root or vim.fn.getcwd()
		if tsc_bin_cache[root] then
			return on_dir(root)
		end

		local candidates = {}
		for _, bin in ipairs({ "tsc", "tsgo" }) do
			candidates[#candidates + 1] = vim.fs.joinpath(root, "node_modules/.bin", bin)
			candidates[#candidates + 1] = bin
		end
		tsc_probe_bins(root, candidates, 1, on_dir)
	end,
	settings = {
		["js/ts"] = {
			tsc = {
				autoDetect = "off",
				documentFormattingProvider = false,
			},
			inlayHints = {
				parameterNames = {
					enabled = "literals",
					suppressWhenArgumentMatchesName = true,
				},
				parameterTypes = { enabled = false },
				variableTypes = { enabled = false },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = false },
				enumMemberValues = { enabled = true },
			},
		},
	},
})

vim.lsp.config("ts_ls", {
	settings = {
		typescript = {
			inlayHints = {
				parameterNames = { enabled = "literals" },
				parameterTypes = { enabled = false },
				variableTypes = { enabled = false },
				propertyDeclarationTypes = { enabled = false },
				functionLikeReturnTypes = { enabled = false },
				enumMemberValues = { enabled = false },
			},
			preferences = {
				quoteStyle = "double",
				importModuleSpecifier = "non-relative",
				importModuleSpecifierEnding = "minimal",
			},
		},
	},
})

vim.lsp.config("vtsls", {
	single_file_support = false,
	handlers = {
		source_definition = function(err, locations) end,
		file_references = function(err, locations) end,
		code_action = function(err, actions) end,
	},
	settings = {
		vtsls = {
			maxTsServerMemory = 8192,
			enableMoveToFileCodeAction = true,
			autoUseWorkspaceTsdk = true,
			experimental = {
				completion = {
					enableServerSideFuzzyMatch = true,
					entriesLimit = 20,
				},
			},
		},
		typescript = {
			preferences = {
				quoteStyle = "double",
				importModuleSpecifier = "non-relative",
				importModuleSpecifierEnding = "minimal",
			},
		},
		javascript = {
			preferences = {
				quoteStyle = "double",
				importModuleSpecifier = "non-relative",
				importModuleSpecifierEnding = "minimal",
			},
		},
	},
})

vim.lsp.enable("jsonls")
vim.lsp.enable("turbo_ls")
vim.lsp.enable("tsc")
-- vim.lsp.enable("ts_ls")
-- vim.lsp.enable("vtsls")
-- vim.lsp.enable("denols")
-- vim.lsp.enable("eslint")
