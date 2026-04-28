local map = vim.keymap.set

-- Basic mappings
map("n", "<Esc>", "<cmd>noh<CR>", { desc = "Clear search highlights" })
map("n", ";", ":", { desc = "CMD enter command mode" })
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle File Explorer" })
map("n", "<C-n>", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle File Explorer" })

-- Navigation & Selection
map({ "n", "v" }, "$", "^", { desc = "Jump to first non-blank character" })
map({ "n", "v" }, "^", "g_", { desc = "Jump to end of line (no trailing space)" })
map("v", ">", ">gv", { desc = "Indent line" })
map("v", "<", "<gv", { desc = "Unindent line" })
map({ "n", "v" }, "x", '"_x', { desc = "Delete char without yanking" })
map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

-- Better window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Terminal navigation
map("t", "ji", "<C-\\><C-n>", { desc = "Escape terminal mode" })
map("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Window left" })
map("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Window down" })
map("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Window up" })
map("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Window right" })

-- Resizing windows
map("n", "<C-Up>", "<cmd>resize +2<CR>")
map("n", "<C-Down>", "<cmd>resize -2<CR>")
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>")
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>")

-- Buffer navigation
map("n", "[b", "<cmd>bprev<CR>", { desc = "Previous buffer" })
map("n", "]b", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- Move lines
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- Scrolling (Comfortable Motion)
map("n", "<C-d>", "<cmd>call comfortable_motion#flick(25)<CR>", { silent = true, desc = "Smooth scroll down" })
map("n", "<C-u>", "<cmd>call comfortable_motion#flick(-25)<CR>", { silent = true, desc = "Smooth scroll up" })

-- LazyGit
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit: Open floating window" })

-- LSP Diagnostic Yanking
map("n", "<leader>ey", function()
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diagnostics = vim.diagnostic.get(0, { lnum = line })
  if #diagnostics == 0 then
    vim.notify("No diagnostics found on this line", vim.log.levels.WARN, { title = "LSP" })
    return
  end
  local msg = diagnostics[1].message
  vim.fn.setreg("+", msg)
  vim.notify("Copied diagnostic: " .. msg:sub(1, 50) .. (msg:len() > 50 and "..." or ""), vim.log.levels.INFO, {
    title = "LSP Diagnostic",
    icon = "󰆏",
  })
end, { desc = "Yank diagnostic error under cursor" })

-- LSP Code Actions
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP: Code Actions" })
map("n", "<leader>fm", function()
  require("conform").format { lsp_fallback = true }
end, { desc = "Format: General format (conform)" })
