-- Open PDFs (and similar) in Okular instead of reading them into a buffer
vim.api.nvim_create_autocmd("BufReadCmd", {
	pattern = { "*.pdf", "*.djvu", "*.epub" },
	callback = function(args)
		local file = vim.fn.fnamemodify(args.file, ":p")
		vim.fn.jobstart({ "okular", file }, { detach = true })

		-- Close the empty placeholder buffer
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(args.buf) then
				vim.api.nvim_buf_delete(args.buf, { force = true })
			end
		end)
	end,
})
