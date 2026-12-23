-- Sync the vaults when nvn quits, if a vault note was saved this session, so
-- edits go out now instead of at the next timer run (or the next login).
-- Detached: quitting stays instant and the sync outlives a closed window.
-- Failures surface the same way as the timer's (nvn-sync notifications).
local vaults = { vim.fn.expand("~/vault"), vim.fn.expand("~/work-vault") }
local saved = false

vim.api.nvim_create_autocmd("BufWritePost", {
	callback = function(args)
		local file = vim.fn.fnamemodify(args.file, ":p")
		for _, vault in ipairs(vaults) do
			if vim.startswith(file, vault .. "/") then
				saved = true
			end
		end
	end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		if saved then
			vim.fn.jobstart({ vim.fn.stdpath("config") .. "/nvn-sync", "auto" }, { detach = true })
		end
	end,
})
