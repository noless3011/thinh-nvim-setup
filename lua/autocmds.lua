local autocmd = vim.api.nvim_create_autocmd

-- Don't auto commenting new lines
autocmd("FileType", {
  pattern = "*",
  command = "setlocal formatoptions-=c formatoptions-=r formatoptions-=o",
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

-- Enhanced Quickfix navigation
autocmd("FileType", {
  pattern = "qf",
  callback = function(event)
    local opts = { buffer = event.buf, nowait = true, remap = false }

    -- Map 'o' to Preview
    vim.keymap.set("n", "o", function()
      local qf_idx = vim.fn.line(".")
      vim.cmd("cc " .. qf_idx)
      vim.cmd("normal! zz")
      local target_win = vim.api.nvim_get_current_win()
      local row = vim.fn.line(".")
      local match_id = vim.fn.matchaddpos("IncSearch", { row }, 999)
      vim.defer_fn(function()
        if vim.api.nvim_win_is_valid(target_win) then
          pcall(vim.fn.matchdelete, match_id, target_win)
        end
      end, 600)
      vim.cmd("wincmd p")
    end, vim.tbl_extend("force", opts, { desc = "Preview quickfix item" }))

    vim.keymap.set("n", "<CR>", "<CR>", vim.tbl_extend("force", opts, { desc = "Jump to quickfix item" }))
    vim.keymap.set("n", "q", "<cmd>cclose<cr>", vim.tbl_extend("force", opts, { desc = "Close quickfix" }))
  end,
})

-- Show diagnostics in a float on cursor hold
local diagnostic_hold_group = vim.api.nvim_create_augroup("UserDiagnosticFloatOnHold", { clear = true })
autocmd({ "CursorHold", "CursorHoldI" }, {
  group = diagnostic_hold_group,
  callback = function()
    local exclude_ft = { "lazy", "mason", "NvimTree", "terminal" }
    if vim.tbl_contains(exclude_ft, vim.bo.filetype) then return end

    -- Don't show if a focusable float is already open
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local config = vim.api.nvim_win_get_config(win)
      if config.relative ~= "" and config.focusable then return end
    end

    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    local diagnostics = vim.diagnostic.get(0, { lnum = line })
    if #diagnostics == 0 then return end

    vim.diagnostic.open_float(nil, {
      focusable = false,
      close_events = { "CursorMoved", "CursorMovedI", "BufHidden", "InsertCharPre" },
      border = "rounded",
      source = "if_many",
      prefix = " ",
      scope = "line",
    })
  end,
})
