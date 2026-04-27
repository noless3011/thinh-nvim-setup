require "nvchad.autocmds"
vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function(event)
    local opts = { buffer = event.buf, nowait = true, remap = false }

    -- 1. Map 'o' to Preview (stay in quickfix, center view, window-level highlight)
    vim.keymap.set("n", "o", function()
      local qf_idx = vim.fn.line('.')
      
      -- Open the reference and center the screen
      vim.cmd('cc ' .. qf_idx)
      vim.cmd('normal! zz')
      
      -- Get window and line info for the target
      local target_win = vim.api.nvim_get_current_win()
      local row = vim.fn.line('.') -- 1-indexed, perfect for matchaddpos

      -- THE FIX: Paint directly to the window using IncSearch, priority 999
      local match_id = vim.fn.matchaddpos("IncSearch", {row}, 999)
      
      -- Timer to cleanly remove the window highlight after 600ms
      vim.defer_fn(function()
        if vim.api.nvim_win_is_valid(target_win) then
          -- pcall prevents errors if you close the window before the timer finishes
          pcall(vim.fn.matchdelete, match_id, target_win)
        end
      end, 600)

      -- Instantly jump back to the Quickfix window
      vim.cmd('wincmd p')
      end, vim.tbl_extend("force", opts, { desc = "Preview quickfix item" }))

      -- 2. Explicitly map <CR> (Enter) to jump to the file and stay there
      vim.keymap.set("n", "<CR>", "<CR>", vim.tbl_extend("force", opts, { desc = "Jump to quickfix item" }))
      
      -- 3. Map <leader>x to close the quickfix window instead of just the buffer
      vim.keymap.set("n", "<leader>x", "<cmd>cclose<cr>", vim.tbl_extend("force", opts, { desc = "Close quickfix" }))
      vim.keymap.set("n", "q", "<cmd>cclose<cr>", vim.tbl_extend("force", opts, { desc = "Close quickfix" }))
      end,
      })

      -- Force 4-space indentation for all filetypes
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
    vim.opt_local.expandtab = true
  end,
})

-- Show diagnostics in a float on cursor hold.
      local diagnostic_hold_group = vim.api.nvim_create_augroup("UserDiagnosticFloatOnHold", { clear = true })
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
      group = diagnostic_hold_group,
      callback = function()
      local exclude_ft = {
        "lazy", "mason", "NvimTree", "terminal",
        "nvcheatsheet", "nvdash", "copilot-chat"
      }

      if vim.tbl_contains(exclude_ft, vim.bo.filetype) then
        return
      end

      -- NEW: Don't show diagnostic float if an LSP hover (or any focusable float) is already open
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local config = vim.api.nvim_win_get_config(win)
        if config.relative ~= "" and config.focusable then
          return
        end
      end

      local line = vim.api.nvim_win_get_cursor(0)[1] - 1

      local diagnostics = vim.diagnostic.get(0, { lnum = line })

      if #diagnostics == 0 then
        return
      end

      local opts = {
        focusable = false,
        close_events = { "CursorMoved", "CursorMovedI", "BufHidden", "InsertCharPre" },
        border = "rounded",
        source = "if_many",
        prefix = " ",
        scope = "line",
      }
      vim.diagnostic.open_float(nil, opts)
      end,
      })

