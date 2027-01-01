-- Must be set before vim-tmux-navigator loads so it doesn't bind its own
-- <C-h/j/k/l> and clobber the nav() maps below.
vim.g.tmux_navigator_no_mappings = 1

-- lazy.nvim, bootstrapped like main nvim's. It installs anything missing (at
-- the commits in lazy-lock.json) and loads it before the rest of this file
-- runs, so a first launch or a cut-off download can't leave a require()
-- below without its plugin. Plugins live in ~/.local/share/nvim-octo/lazy.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	local out = vim.fn.system({
		"git", "clone", "--filter=blob:none", "--branch=stable", "https://github.com/folke/lazy.nvim.git", lazypath,
	})
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n", "ErrorMsg" }, { out, "WarningMsg" } }, true, {})
		return
	end
end
vim.opt.rtp:prepend(lazypath)

-- Plain specs, set up imperatively below (nothing is lazy-loaded).
require("lazy").setup({
	"folke/which-key.nvim",
	"nvim-lua/plenary.nvim",
	"nvim-tree/nvim-web-devicons",
	"folke/snacks.nvim",
	"lmantw/themify.nvim",
	"christoomey/vim-tmux-navigator",
	"MunifTanjim/nui.nvim",
	"folke/noice.nvim",
	"pwntester/octo.nvim",
}, {
	rocks = { enabled = false }, -- no plugin here needs luarocks
	change_detection = { notify = false },
})

-- themify self-installs the listed colorschemes (git) into its data dir.
-- Run :Themify install once after first launch, then :Themify to pick.
-- Set up before octo so the colorscheme applies even if octo.setup errors
-- (e.g. gh missing) — octo highlights need an active theme to look right.
local themify = require("themify")
themify.setup({
	"folke/tokyonight.nvim",
	-- The repo root is a monorepo since 5.x; the installable nvim theme is
	-- published on the `neovim` branch.
	{ "sho-87/kanagawa-paper.nvim", branch = "neovim" },
	"catppuccin/nvim",
	"rose-pine/neovim",
})
-- Apply a default only when nothing is picked yet; a :Themify choice persists
-- in themify/state.json and takes over on next launch.
-- themify doesn't auto-install colorschemes: on a fresh box the default isn't
-- cloned yet, so install it (and the rest) then apply the default once it lands.
-- get_current/set_current/Manager/Event live in themify.api, not the setup module.
local themify_api = require("themify.api")
if themify_api.get_current() == vim.NIL then
	local DEFAULT_ID, DEFAULT_THEME = "folke/tokyonight.nvim", "tokyonight"
	if themify_api.Manager.get(DEFAULT_ID).status == "installed" then
		themify_api.set_current(DEFAULT_ID, DEFAULT_THEME)
	else
		-- install completion fires in a fast event context (libuv callback);
		-- defer so load_theme's option reads are legal.
		themify_api.Event.listen("colorscheme-installed", function(id)
			if id == DEFAULT_ID then
				vim.schedule(function()
					themify_api.set_current(DEFAULT_ID, DEFAULT_THEME)
				end)
			end
		end)
		themify_api.Manager.install() -- clones all not_installed; applies default on finish
	end
end

require("snacks").setup({
	dashboard = {
		enabled = true,
		preset = {
			header = table.concat({
				"    ___  ___    ___         _               ",
				"   / _ \\/ _ \\  / _ \\___ ___(_)__ _    __    ",
				"  / ___/ , _/ / , _/ -_) V / / -_) |/|/ /   ",
				" /_/  /_/|_| /_/|_|\\__/\\_/_/\\__/|__,__/    ",
				"",
				"        octo.nvim · gh pull requests         ",
			}, "\n"),
			keys = {
				{ icon = " ", key = "l", desc = "PR list", action = ":Octo pr list" },
				{ icon = " ", key = "s", desc = "PR search", action = ":Octo pr search" },
				{ icon = " ", key = "r", desc = "Resume review", action = ":Octo review resume" },
				{ icon = " ", key = "c", desc = "PR checkout", action = ":Octo pr checkout" },
				{
					icon = " ",
					key = "e",
					desc = "Open PR by number",
					action = function()
						vim.ui.input({ prompt = "PR number: " }, function(n)
							if n and n ~= "" then
								vim.cmd("Octo pr edit " .. n)
							end
						end)
					end,
				},
				{ icon = " ", key = "a", desc = "Octo actions (all)", action = ":Octo actions" },
				{ icon = " ", key = "H", desc = "Health check", action = ":checkhealth octo" },
				{ icon = " ", key = "t", desc = "Theme", action = ":Themify" },
				{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
		},
	},
})

-- Floating, centered command line + search (matches main config).
require("noice").setup({
	cmdline = { enabled = true, view = "cmdline_popup" },
	notify = { enabled = false },
	lsp = { progress = { enabled = false } },
})

-- Ctrl-h/j/k/l pane navigation across nvim splits + tmux + herdr.
--   inside tmux  -> vim-tmux-navigator (uses $TMUX)
--   inside herdr -> move nvim split; at edge hand off to `herdr pane focus`
--   plain nvim   -> just wincmd
local function nav(dir, wincmd, tmux_cmd)
	return function()
		if vim.env.TMUX then
			vim.cmd(tmux_cmd)
		elseif vim.env.HERDR_PANE_ID then
			local cur = vim.api.nvim_get_current_win()
			vim.cmd("wincmd " .. wincmd)
			if cur == vim.api.nvim_get_current_win() then
				vim.system({ "herdr", "pane", "focus", "--direction", dir, "--pane", vim.env.HERDR_PANE_ID })
			end
		else
			vim.cmd("wincmd " .. wincmd)
		end
	end
end
vim.keymap.set("n", "<c-h>", nav("left", "h", "TmuxNavigateLeft"), { desc = "Nav left (nvim/tmux/herdr)" })
vim.keymap.set("n", "<c-j>", nav("down", "j", "TmuxNavigateDown"), { desc = "Nav down (nvim/tmux/herdr)" })
vim.keymap.set("n", "<c-k>", nav("up", "k", "TmuxNavigateUp"), { desc = "Nav up (nvim/tmux/herdr)" })
vim.keymap.set("n", "<c-l>", nav("right", "l", "TmuxNavigateRight"), { desc = "Nav right (nvim/tmux/herdr)" })
vim.keymap.set("n", "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>", { desc = "Nav previous" })

-- Jump diff hunks in octo review diffs. octo shadows ]c/[c with comment-nav,
-- but the windows are real diff-mode, so `normal! ]c` bypasses the remap.
vim.keymap.set("n", "]h", function()
	if vim.wo.diff then vim.cmd("normal! ]c") end
end, { desc = "Next diff hunk" })
vim.keymap.set("n", "[h", function()
	if vim.wo.diff then vim.cmd("normal! [c") end
end, { desc = "Prev diff hunk" })

local wk = require("which-key")
wk.setup({
	preset = "modern",
	show_help = true,
	show_keys = true,
})

wk.add({
	-- Quit on <leader>Q, not <leader>q: octo binds <leader>qa (approve PR) in PR
	-- buffers, so keeping q free avoids the prefix clash / timeout delay.
	{ "<leader>Q", "<cmd>q<cr>", desc = "Quit window" },
	{ "<leader>t", group = "Theme" },
	{ "<leader>tt", "<cmd>Themify<cr>", desc = "Toggle theme" },
	{ "<leader>r", group = "Review" },
	-- PR launchers
	{ "<leader>l", "<cmd>Octo pr list<cr>", desc = "PR list" },
	{ "<leader>s", "<cmd>Octo pr search<cr>", desc = "PR search" },
	{ "<leader>o", "<cmd>Octo pr browser<cr>", desc = "Open PR in browser" },
	{ "<leader>d", "<cmd>Octo pr diff<cr>", desc = "PR diff" },
	{ "<leader>c", "<cmd>Octo pr checkout<cr>", desc = "PR checkout (branch locally)" },
	{ "<leader>a", "<cmd>Octo actions<cr>", desc = "Octo actions (all commands)" },
	{ "<leader>R", "<cmd>Octo pr reload<cr>", desc = "PR reload" },
	{
		"<leader>e",
		function()
			vim.ui.input({ prompt = "PR number: " }, function(n)
				if n and n ~= "" then
					vim.cmd("Octo pr edit " .. n)
				end
			end)
		end,
		desc = "PR edit (by number)",
	},
	-- Review flow
	{ "<leader>rs", "<cmd>Octo review start<cr>", desc = "Review start" },
	{ "<leader>rr", "<cmd>Octo review resume<cr>", desc = "Review resume" },
	{ "<leader>rc", "<cmd>Octo review submit<cr>", desc = "Review submit (commit)" },
	{ "<leader>rx", "<cmd>Octo review discard<cr>", desc = "Review discard" },
})

-- Last: octo.setup shells out to `gh` and errors if it's missing. Keeping it at
-- the end means everything above still loads on a box without gh.
require("octo").setup({
	picker = "snacks",
	mappings = {
		submit_win = {
			-- default <C-a> is swallowed by herdr's prefix (ctrl+a)
			approve_review = { lhs = "<C-y>", desc = "approve review" },
		},
	},
})
