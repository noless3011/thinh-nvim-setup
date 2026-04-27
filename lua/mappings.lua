require "nvchad.mappings"

local map = vim.keymap.set
local M = {}

local function with_gitsigns(callback)
  local ok, gs = pcall(require, "gitsigns")
  if ok then
    callback(gs)
  end
end

-- =============================================================================
-- 1. Direct Mappings (Standard Neovim Style)
-- =============================================================================

-- CMD enter command mode
map("n", ";", ":", { desc = "CMD enter command mode" })

-- Navigation & Selection
map({ "n", "v" }, "$", "g_l", { desc = "End of line (no trailing space)" })
map("v", ">", ">gv", { desc = "Indent line" })
map("v", "<", "<gv", { desc = "Unindent line" })

-- Toggle Markdown Render
map("n", "<leader>mp", function()
  require("render-markdown").toggle()
end, { desc = "Markdown: Toggle Render" })

-- Explicitly Restore NvimTree Toggle (Ctrl + n)
map("n", "<C-n>", "<cmd>NvimTreeToggle<cr>", { desc = "NvimTree: Toggle Explorer" })
map("n", "gr", vim.lsp.buf.references, { desc = "LSP: Goto References" })

map({ "n", "v" }, "x", '"_x', { desc = "Delete char without yanking" })
map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

-- Scrolling (Comfortable Motion)
map("n", "<C-d>", "<cmd>call comfortable_motion#flick(25)<CR>", { silent = true, desc = "Smooth scroll down" })
map("n", "<C-u>", "<cmd>call comfortable_motion#flick(-25)<CR>", { silent = true, desc = "Smooth scroll up" })

-- Gitsigns Mappings
map("n", "]c", function()
  if vim.wo.diff then
    return "]c"
  end
  vim.schedule(function()
    with_gitsigns(function(gs)
      gs.next_hunk()
    end)
  end)
  return "<Ignore>"
end, { expr = true, desc = "Jump to next hunk" })

map("n", "[c", function()
  if vim.wo.diff then
    return "[c"
  end
  vim.schedule(function()
    with_gitsigns(function(gs)
      gs.prev_hunk()
    end)
  end)
  return "<Ignore>"
end, { expr = true, desc = "Jump to prev hunk" })

map("n", "<leader>rh", function()
  with_gitsigns(function(gs)
    gs.reset_hunk()
  end)
end, { desc = "Reset hunk" })
map("n", "<leader>ph", function()
  with_gitsigns(function(gs)
    gs.preview_hunk()
  end)
end, { desc = "Preview hunk" })
map("n", "<leader>td", function()
  with_gitsigns(function(gs)
    gs.toggle_deleted()
  end)
end, { desc = "Toggle deleted" })
map("n", "<leader>gb", function()
  with_gitsigns(function(gs)
    gs.blame_line()
  end)
end, { desc = "Blame line" })

-- LazyGit
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit: Open floating window" })
-- =============================================================================
-- 2. NvChad Table Mappings (M Table Style)
-- =============================================================================

M.general = {
  n = {
    -- You can also put it here to be safe
    ["<C-n>"] = { "<cmd>NvimTreeToggle<cr>", "Toggle nvimtree" },
  },
}

M.terminal = {
  t = {
    -- Move from terminal to other panes directly
    ["ji"] = { "<C-\\><C-n>", "Escape terminal mode" },
    ["<C-h>"] = { "<C-\\><C-n><C-w>h", "Window left" },
    ["<C-j>"] = { "<C-\\><C-n><C-w>j", "Window down" },
    ["<C-k>"] = { "<C-\\><C-n><C-w>k", "Window up" },
    ["<C-l>"] = { "<C-\\><C-n><C-w>l", "Window right" },
  },
}
-- Global filter state initialization (if not already done)
_G.cmp_filter_kind = _G.cmp_filter_kind or nil

local function set_cmp_filter(kind)
  _G.cmp_filter_kind = kind
  local msg = kind and ("Filtering suggestions by: " .. kind) or "Filter reset: showing all"
  vim.notify(msg, vim.log.levels.INFO, { title = "CMP Filter" })
end

-- Change "filter" to "Filter"
vim.api.nvim_create_user_command("Filter", function(opts)
  local arg = opts.args:lower()
  if arg == "class" then
    set_cmp_filter "class"
  elseif arg == "function" or arg == "func" then
    set_cmp_filter "function"
  elseif arg == "variable" or arg == "var" then
    set_cmp_filter "variable"
  elseif arg == "text" then
    set_cmp_filter "text"
  else
    set_cmp_filter(nil) -- Reset
  end
end, {
  nargs = "?",
  complete = function()
    return { "class", "function", "variable", "text", "reset" }
  end,
  desc = "Filter completion suggestions by type",
})
-- Disable NvChad default <leader>e (Focus NvimTree) to allow <leader>ey to work
map("n", "<leader>e", "<nop>", { desc = "Disable NvChad default <leader>e" })

map("n", "<leader>ey", function()
  -- Get all diagnostics for the current buffer and current line
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diagnostics = vim.diagnostic.get(0, { lnum = line })

  if #diagnostics == 0 then
    vim.notify("No diagnostics found on this line", vim.log.levels.WARN, { title = "LSP" })
    return
  end

  -- Get the message of the first diagnostic on this line
  -- You could also sort by column to get the one closest to the cursor
  local msg = diagnostics[1].message

  -- Yank to the system clipboard register (+)
  vim.fn.setreg("+", msg)

  -- Provide visual feedback using notify
  vim.notify("Copied diagnostic: " .. msg:sub(1, 50) .. (msg:len() > 50 and "..." or ""), vim.log.levels.INFO, {
    title = "LSP Diagnostic",
    icon = "󰆏",
  })
end, { desc = "Yank diagnostic error under cursor" })
-- LSP Code Actions (Show and Apply Fixes)
map("n", "<leader>ef", vim.lsp.buf.code_action, { desc = "LSP: [E]rror [F]ix / Code Actions" })

map("n", "<leader>fm", function()
  require("conform").format { lsp_fallback = true }
end, { desc = "Format: General format (conform)" })

-- THIS MUST BE AT THE VERY BOTTOM
return M
