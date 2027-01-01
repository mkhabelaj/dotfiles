return {
	"lmantw/themify.nvim",
	lazy = false,
	priority = 999,

	opts = {
		"folke/tokyonight.nvim",
		-- The repo root is a monorepo since 5.x; the installable nvim theme is
		-- published on the `neovim` branch.
		{ "sho-87/kanagawa-paper.nvim", branch = "neovim" },
		"catppuccin/nvim",
		"rose-pine/neovim",
	},

	keys = {
		{
			"<leader>tt",
			"<cmd>Themify<CR>",
			desc = "Toggle theme",
		},
	},
}
