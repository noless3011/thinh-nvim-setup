local autocmd = vim.api.nvim_create_autocmd

-- Don't auto commenting new lines
autocmd("FileType", {
  pattern = "*",
  command = "set local formatoptions-=c formatoptions-=r formatoptions-=o",
})

-- Highlight on yank
autocmd("TextYankPost", {
  callback = function()
    vim.highlight.on_yank({
      higroup = "IncSearch",
      timeout = 40,
    })
  end,
})
