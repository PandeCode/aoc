vim.filetype.add({ extension = { rkt = "racket", rktl = "racket", scrbl = "racket" } })
vim.g.run_cmd = "racket " .. vim.fn.expand("%:p")

vim.api.nvim_create_autocmd("FileType", {
	pattern = "racket",
	callback = function(ev)
		vim.bo[ev.buf].shiftwidth = 2
		vim.bo[ev.buf].expandtab = true
		vim.bo[ev.buf].commentstring = ";; %s"
		vim.bo[ev.buf].lisp = true
		vim.lsp.start({
			name = "racket-langserver",
			cmd = { "racket", "-l", "racket-langserver" },
			root_dir = vim.fs.root(ev.buf, { "info.rkt", ".git" }),
		})
		vim.keymap.set("n", "<localleader>r", "<cmd>!racket %<cr>", { buffer = ev.buf })
	end,
})
