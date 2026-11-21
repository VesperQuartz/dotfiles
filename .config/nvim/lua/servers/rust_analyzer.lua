vim.lsp.enable("rust_analyzer")

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			checkOnSave = {
				command = "clippy",
			},
			inlayHints = {
				bindingModeHints = { enable = true },
				closureCaptureHints = { enable = true },
				closureReturnTypeHints = { enable = "always" },
				discriminantHints = { enable = "always" },
				expressionAdjustmentHints = { enable = "always" },
				lifetimeElisionHints = { enable = "always" },
				parameterHints = { enable = true },
				reborrowHints = { enable = "always" },
				typeHints = { enable = true },
			},
		},
	},
})
